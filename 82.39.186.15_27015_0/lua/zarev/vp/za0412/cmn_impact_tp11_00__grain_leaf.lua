-- oink.industries
-- lua source: lua/zarev/vp/za0412/cmn_impact_tp11_00__grain_leaf.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.RandomAttr[1]
			r13 = A.ScaleAttr[1]
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = (r4 * r4)
			r17 = fma(r7, r7, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r6, r6, r16)
			r16 = fma(r10, r10, r17)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = fma(r9, r9, r15)
			r15 = sqrt(r17)
			r19 = mn(0.0, r12)
			r20 = sqrt(r18)
			r21 = (r19 + (-0.0))
			r19 = clamp(r21, 0.0, 1.0)
			r21 = (r14 > 0.0)
			r22 = (r15 > 0.0)
			r23 = (r19 + r13)
			r19 = (r20 > 0.0)
			r13 = r20
			r20 = r18
			r24 = r14
			r14 = r15
			if r21 then
				r15 = rsq(r16)
				r16 = r15
			else
				r16 = 0
			end
			r15 = r16
			if (not r21) then
				r15 = 0
			end
			K[25] = r15
			if r22 then
				r16 = rsq(r17)
				r13 = r16
			end
			r16 = r13
			if r19 then
				r13 = rsq(r18)
				r20 = r13
			end
			if (not r19) then
				r24 = 0
			end
			K[31] = r24
			if (not r19) then
				r14 = 0
			end
			K[12] = r14
			if (not r22) then
				r16 = 0
			end
			K[11] = r16
			if r21 then
				r14 = (r15 * r2)
				K[9] = r14
			else
				K[9] = 0
			end
			if r21 then
				r14 = (r15 * r7)
				K[23] = r14
			else
				K[23] = 0
			end
			if r22 then
				r14 = (r16 * r5)
				K[29] = r14
			else
				K[29] = 0
			end
			if r22 then
				r14 = (r16 * r8)
				K[28] = r14
			else
				K[28] = 0
			end
			if r19 then
				r14 = (r20 * r4)
				K[30] = r14
			else
				K[30] = 0
			end
			if r19 then
				r14 = (r20 * r6)
				K[12] = r14
			end
			if r19 then
				r19 = (r20 * r9)
				K[31] = r19
			end
			if r21 then
				r21 = (r15 * r10)
				K[25] = r21
			end
			if r22 then
				r22 = (r16 * r11)
				K[11] = r22
			end
			r22 = (1.0 / r3)
			r3 = (r1 * r22)
			r22 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r15 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r20 = (r12 * 2.0)
			r14 = floor(r20)
			r20 = (r3 >= 0.10000000149011612)
			r24 = (r20 and 1.0 or 0.0)
			r20 = (r9 * r22)
			r9 = (r6 * r22)
			r6 = (r4 * r22)
			r22 = (r15 * 2.0)
			r4 = fma(r10, r16, r20)
			r20 = floor(r22)
			r22 = fma(r7, r16, r9)
			r9 = fma(r2, r16, r6)
			r16 = (r12 + r15)
			r2 = (r15 + r19)
			r6 = (r12 + r19)
			r7 = fma(r11, r21, r4)
			r4 = fma(r16, 0.5, (-0.5))
			r16 = fma(r2, 0.5, (-0.5))
			r2 = fma(r6, 0.5, (-0.5))
			r6 = fma(r8, r21, r22)
			r22 = (r3 + 0)
			r8 = (r14 < 0.0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = (r4 * 0)
			r4 = fma(r5, r21, r9)
			r5 = (r16 * 0)
			r16 = (r19 * 2.0)
			r21 = floor(r16)
			r16 = (r14 > 0.0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r11)
			r11 = (r16 + r14)
			r14 = (r21 < 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = (r21 > 0.0)
			r21 = (r14 and 1.0 or 0.0)
			r14 = (r20 < 0.0)
			r9 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.10000000149011612))
			r10 = (r20 > 0.0)
			r20 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.46000000834465027))
			r13 = fma(5.8000000447034825, r22, 0.41999998688697815)
			r18 = fma(5.8000000447034825, r22, 0.41999998688697815)
			r17 = fma(5.8000000447034825, r22, 0.41999998688697815)
			r22 = fma(r14, 0, 1)
			r25 = fma(r14, 0, 1)
			r26 = fma(r14, 0, 1)
			r14 = fma((-1.8518518804686228), r10, 1)
			r27 = (0.0 - r9)
			r9 = (r27 + r20)
			r20 = (0.0 - r16)
			r16 = (r20 + r21)
			r21 = (r3 >= 0)
			r20 = (r21 and 1.0 or 0.0)
			r21 = (r2 * 0)
			r2 = fma((-1.8518518804686228), r10, 1)
			r27 = fma((-1.8518518804686228), r10, 1)
			r10 = fma(r8, 2.0, 0.052359879016876221)
			r8 = fma(r20, (-0.41999998688697815), 0.41999998688697815)
			r28 = fma(r20, (-0.41999998688697815), 0.41999998688697815)
			r29 = fma(r20, (-0.41999998688697815), 0.41999998688697815)
			r30 = (0.0 - r24)
			r31 = fma(r20, r30, r20)
			r20 = A.EmtMat0Attr[4]
			r30 = fma(r5, 2.0, 0.052359879016876221)
			r5 = (r3 >= 0.46000000834465027)
			r32 = (r5 and 1.0 or 0.0)
			r5 = fma(r21, 2.0, 0.052359879016876221)
			r21 = A.InitRotateAttr[1]
			r33 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = (r9 * 0)
			r9 = fma(r18, r31, r29)
			r29 = A.EmtMat1Attr[4]
			r18 = (0.0 - r32)
			r36 = fma(r24, r18, r24)
			r24 = fma(r13, r31, r28)
			r13 = fma(r17, r31, r8)
			r8 = (r16 * 0)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r25, r36, r9)
			r25 = A.EmtMat2Attr[4]
			r9 = fma(r22, r36, r24)
			r24 = (r10 * r35)
			r22 = fma(r26, r36, r13)
			r13 = (r30 * r8)
			r36 = (r11 * 0)
			r11 = (0.0 - r3)
			r26 = fma(r32, r11, r32)
			r32 = fma(r24, (-2.0), r10)
			r10 = A.ScaleAttr[2]
			K[18] = (r4 + r20)
			r4 = fma(r13, (-2.0), r30)
			r13 = fma(r2, r26, r9)
			r2 = (r35 * r21)
			r35 = (r36 * r34)
			r9 = (r8 * r33)
			r8 = (0.0 - W[17][1])
			r30 = (K[18] + r8)
			K[26] = (r6 + r29)
			r6 = (r5 * r36)
			r36 = fma(r2, (-2.0), r21)
			r21 = A.ScaleAttr[3]
			r2 = fma(r35, (-2.0), r34)
			r35 = fma(r9, (-2.0), r33)
			r33 = (r30 * r30)
			r30 = (0.0 - W[17][2])
			r9 = (K[26] + r30)
			K[14] = (r7 + r25)
			r7 = (r15 + (-0.5))
			r15 = (r19 + (-0.5))
			r19 = (r12 + (-0.5))
			r12 = fma(r27, r26, r16)
			r27 = fma(r9, r9, r33)
			r33 = fma(r6, (-2.0), r5)
			r5 = fma(r7, 6.2831854820251465, r35)
			r35 = fma(r15, 6.2831854820251465, r2)
			r15 = fma(r19, 6.2831854820251465, r36)
			r19 = fma(r14, r26, r22)
			r26 = fma(r3, 0, r13)
			r13 = fma(r3, 0, r12)
			r12 = (0.0 - W[17][3])
			r22 = (K[14] + r12)
			r12 = fma(r4, r1, r5)
			r4 = fma(r33, r1, r35)
			r33 = fma(r32, r1, r15)
			r1 = fma(r3, 0, r19)
			r3 = (r23 * r26)
			r23 = (r13 * r10)
			r10 = fma(r22, r22, r27)
			r22 = sqrt(r10)
			r10 = cos(r4)
			r27 = sin(r33)
			r13 = (r1 * r21)
			K[34] = (r3 * D[3][2])
			r3 = cos(r12)
			K[13] = (r23 * D[3][3])
			r23 = cos(r33)
			K[10] = (r13 * D[3][4])
			r13 = sin(r12)
			r12 = mn(r22, 5)
			K[19] = sin(r4)
			K[16] = (r12 * 0.20000000000000001)
			K[15] = (r10 * r3)
			r12 = (r3 * r23)
			K[17] = (r10 * r23)
			r4 = (r27 * r3)
			r3 = (r27 * r13)
			r22 = (r13 * r23)
			K[22] = (r10 * r13)
			K[24] = (r27 * r10)
			K[7] = fma(K[19], r12, r3)
			r27 = (0.0 - r22)
			K[8] = fma(K[19], r4, r27)
			r27 = (0.0 - r4)
			K[32] = fma(K[19], r22, r27)
			K[33] = fma(K[19], r3, r12)
			K[21] = (0.0 - K[18])
			K[20] = (0.0 - K[26])
			K[27] = (0.0 - K[14])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r5)
			r5 = (K[34] * r8)
			r8 = (K[10] * r7)
			r7 = (0.0 - r6)
			r9 = (K[19] * r7)
			r7 = (K[17] * r6)
			r10 = fma(K[15], r5, r9)
			r9 = fma(K[7], r5, r7)
			r7 = (K[24] * r6)
			r11 = fma(K[22], r8, r10)
			r10 = (0.0 * r6)
			r6 = fma(K[32], r8, r9)
			r9 = fma(K[8], r5, r7)
			r7 = (0.0 + r11)
			r11 = fma(0.0, r5, r10)
			r5 = (0.0 + r6)
			r6 = fma(K[33], r8, r9)
			r9 = (r7 * K[30])
			r10 = (r7 * K[12])
			r12 = fma(0.0, r8, r11)
			r11 = (0.0 + r6)
			r6 = fma(r5, K[9], r9)
			r9 = fma(r5, K[23], r10)
			r10 = (r12 + 1.0)
			r12 = (r7 * K[31])
			r7 = fma(r11, K[29], r6)
			r6 = fma(r11, K[28], r9)
			r9 = fma(r5, K[25], r12)
			r5 = fma(K[18], r10, r7)
			r7 = fma(K[26], r10, r6)
			r6 = fma(r11, K[11], r9)
			r9 = (K[21] + r5)
			r5 = (K[20] + r7)
			r7 = fma(K[14], r10, r6)
			r10 = fma(r9, K[16], K[18])
			r9 = fma(r5, K[16], K[26])
			r5 = (K[27] + r7)
			r7 = fma(r5, K[16], K[14])
			r5 = (r10 * W[8][1])
			r6 = fma(r9, W[8][2], r5)
			r5 = fma(r7, W[8][3], r6)
			r6 = (r10 * W[10][1])
			r11 = (r10 * W[9][1])
			r12 = (r10 * W[11][1])
			r10 = fma(r9, W[10][2], r6)
			r6 = fma(r9, W[9][2], r11)
			r11 = fma(r9, W[11][2], r12)
			r12 = fma(r7, W[10][3], r10)
			r10 = fma(r7, W[9][3], r6)
			r6 = fma(r7, W[11][3], r11)
			r11 = (r6 + W[11][4])
			r6 = (r10 + W[9][4])
			r10 = (r12 + W[10][4])
			r12 = (r5 + W[8][4])
			r3 = r12
			r2 = r6
			r1 = r10
			r4 = r11
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

