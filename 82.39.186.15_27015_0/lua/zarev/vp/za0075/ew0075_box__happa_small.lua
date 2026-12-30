-- oink.industries
-- lua source: lua/zarev/vp/za0075/ew0075_box__happa_small.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			K[16] = A.EmtMat0Attr[3]
			r5 = A.EmtMat1Attr[1]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat1Attr[3]
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r4 * r4)
			r12 = (r2 * r2)
			r13 = (K[16] * K[16])
			r14 = fma(r5, r5, r11)
			r11 = fma(r6, r6, r12)
			r12 = A.RandomAttr[1]
			r15 = fma(r7, r7, r13)
			r13 = fma(r8, r8, r14)
			r14 = fma(r9, r9, r11)
			r11 = sqrt(r13)
			r16 = fma(r10, r10, r15)
			r15 = sqrt(r14)
			r17 = sqrt(r16)
			r18 = (r11 > 0.0)
			r11 = A.ScaleAttr[1]
			r19 = (r15 > 0.0)
			r20 = (r17 > 0.0)
			r21 = mn(0.0, r12)
			r22 = r13
			r23 = r17
			r17 = r15
			if r18 then
				r15 = rsq(r13)
				r22 = r15
			end
			if r19 then
				r15 = rsq(r14)
				r14 = r15
			else
				r14 = 0
			end
			r15 = r14
			if r20 then
				r14 = rsq(r16)
				r16 = r14
			else
				r16 = 0
			end
			r14 = r16
			if (not r18) then
				r23 = 0
			end
			r16 = (r21 + (-0.0))
			r21 = clamp(r16, 0.0, 1.0)
			K[9] = r23
			if (not r19) then
				r15 = 0
			end
			K[17] = r15
			if (not r19) then
				r17 = 0
			end
			K[21] = r17
			if (not r20) then
				r14 = 0
			end
			K[24] = r14
			r17 = (r21 + r11)
			if r18 then
				r21 = (r22 * r4)
				K[9] = r21
			end
			if r18 then
				r21 = (r22 * r5)
				K[31] = r21
			else
				K[31] = 0
			end
			if r19 then
				r21 = (r15 * r2)
				K[28] = r21
			else
				K[28] = 0
			end
			if r19 then
				r21 = (r15 * r6)
				K[21] = r21
			end
			if r20 then
				r21 = (r14 * K[16])
				r11 = r21
			else
				r11 = 0
			end
			K[22] = r11
			if r20 then
				r11 = (r14 * r7)
				K[19] = r11
			else
				K[19] = 0
			end
			if r18 then
				r18 = (r22 * r8)
				K[29] = r18
			else
				K[29] = 0
			end
			if r19 then
				r19 = (r15 * r9)
				K[17] = r19
			end
			if r20 then
				r19 = (r14 * r10)
				K[24] = r19
			end
			if (not r20) then
				K[22] = 0
			end
			r20 = (1.0 / r3)
			r3 = (r1 * r20)
			r20 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r14 = (r3 + (-0.10000000149011612))
			r15 = (r3 >= 0.10000000149011612)
			r18 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.79000002145767212))
			r22 = (r12 + r20)
			r11 = (r20 + r19)
			r21 = (r12 + r19)
			r23 = fma(r22, 0.5, (-0.5))
			r22 = fma(r11, 0.5, (-0.5))
			r11 = fma(r21, 0.5, (-0.5))
			r21 = (r23 * 0.087266460061073303)
			r23 = (r22 * 0.087266460061073303)
			r22 = (r11 * 0.087266460061073303)
			r11 = (r12 * 2.0)
			r16 = floor(r11)
			r11 = (r16 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r16 > 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r24 = (r19 * 2.0)
			r25 = floor(r24)
			r24 = fma(9.9999998509883898, r11, 0)
			r26 = fma(9.9999998509883898, r11, 0)
			r27 = fma(9.9999998509883898, r11, 0)
			r11 = (r20 * 2.0)
			r28 = floor(r11)
			r11 = (0.0 - r13)
			r13 = (r11 + r16)
			r16 = fma(0, r14, 1)
			r11 = (r3 >= 0)
			r29 = (r11 and 1.0 or 0.0)
			r11 = fma(0, r14, 1)
			r30 = fma(0, r14, 1)
			r14 = fma(r29, 0, 0)
			r31 = fma((-4.7619052484733402), r15, 1)
			r32 = (r25 > 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = fma(r29, 0, 0)
			r34 = (r28 < 0.0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = fma((-4.7619052484733402), r15, 1)
			r36 = (r28 > 0.0)
			r28 = (r36 and 1.0 or 0.0)
			r36 = fma(r29, 0, 0)
			r37 = (r25 < 0.0)
			r25 = (r37 and 1.0 or 0.0)
			r37 = (0.0 - r18)
			r38 = fma(r29, r37, r29)
			r29 = (r3 >= 0.79000002145767212)
			r37 = (r29 and 1.0 or 0.0)
			r29 = (0.0 - r35)
			r35 = (r29 + r28)
			r28 = fma((-4.7619052484733402), r15, 1)
			r15 = (0.0 - r25)
			r25 = (r15 + r33)
			r33 = fma(r24, r38, r32)
			r32 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = (0.0 - r37)
			r39 = fma(r18, r29, r18)
			r18 = fma(r26, r38, r36)
			r36 = fma(r27, r38, r14)
			r27 = (r35 * 1)
			r35 = (0.0 - r3)
			r14 = fma(r37, r35, r37)
			r37 = A.ScaleAttr[2]
			r35 = fma(r11, r39, r33)
			r11 = (r25 * 1)
			r25 = fma(r16, r39, r18)
			r18 = (r13 * 1)
			r13 = fma(r34, r14, r35)
			r34 = fma(r30, r39, r36)
			r30 = fma(r21, 2.0, 0.17453292012214661)
			r21 = fma(r23, 2.0, 0.17453292012214661)
			r23 = fma(r22, 2.0, 0.17453292012214661)
			r22 = fma(r31, r14, r25)
			r31 = fma(r28, r14, r34)
			r14 = (r19 + (-0.5))
			r19 = (r27 * r32)
			r28 = (r11 * r24)
			r34 = (r18 * r15)
			r25 = (r30 * r27)
			r27 = (r23 * r18)
			r18 = (r21 * r11)
			r11 = fma(r19, (-2.0), r32)
			r32 = A.ScaleAttr[3]
			r19 = fma(r28, (-2.0), r24)
			r24 = fma(r34, (-2.0), r15)
			r15 = (r12 + (-0.5))
			r12 = (r20 + (-0.5))
			r20 = fma(r25, (-2.0), r30)
			r30 = fma(r27, (-2.0), r23)
			r23 = fma(r14, 6.2831854820251465, r24)
			r24 = fma(r15, 6.2831854820251465, r11)
			r11 = fma(r18, (-2.0), r21)
			r21 = fma(r12, 6.2831854820251465, r19)
			r12 = fma(r3, 0, r22)
			r22 = fma(r3, 0, r13)
			r13 = fma(r30, r1, r23)
			r30 = fma(r20, r1, r24)
			r20 = fma(r3, 0, r31)
			r3 = fma(r11, r1, r21)
			r11 = (r12 * r37)
			r37 = (r17 * r22)
			r17 = sin(r30)
			r22 = (r20 * r32)
			r20 = cos(r30)
			r30 = cos(r13)
			K[11] = (r11 * D[3][3])
			r11 = sin(r13)
			K[23] = (r37 * D[3][2])
			r37 = sin(r3)
			K[32] = (r22 * D[3][4])
			r22 = cos(r3)
			r3 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r12 = A.EmtMat0Attr[4]
			K[30] = (r30 * r17)
			K[27] = (r30 * r20)
			r21 = (r17 * r37)
			K[25] = (0.0 - r11)
			r1 = (r17 * r22)
			r17 = (r20 * r22)
			K[37] = (r30 * r22)
			r22 = A.EmtMat1Attr[4]
			r31 = (r20 * r37)
			K[33] = (r30 * r37)
			K[14] = fma(r11, r17, r21)
			r30 = (0.0 - r31)
			K[15] = fma(r11, r1, r30)
			r30 = (0.0 - r1)
			K[36] = fma(r11, r31, r30)
			K[12] = fma(r11, r21, r17)
			r21 = (r8 * r3)
			r11 = (r5 * r3)
			r17 = (r4 * r3)
			r3 = A.EmtMat2Attr[4]
			r31 = fma(r9, r13, r21)
			r21 = fma(r6, r13, r11)
			r11 = fma(r2, r13, r17)
			r13 = A.LocalDiffAttr[1]
			r17 = A.LocalDiffAttr[2]
			r30 = A.LocalDiffAttr[3]
			r1 = fma(K[16], r32, r11)
			r11 = fma(r7, r32, r21)
			K[10] = (r1 + r12)
			r12 = fma(r10, r32, r31)
			K[18] = (r11 + r22)
			K[20] = (r12 + r3)
			r3 = (r8 * r13)
			K[26] = (0.0 - K[10])
			r8 = (r5 * r13)
			K[7] = (0.0 - K[18])
			r5 = (r4 * r13)
			K[35] = (0.0 - K[20])
			r13 = fma(r9, r17, r3)
			r3 = fma(r6, r17, r8)
			r8 = fma(r2, r17, r5)
			r17 = fma(r7, r30, r3)
			r3 = fma(r10, r30, r13)
			r10 = fma(K[16], r30, r8)
			K[8] = (0.0 + r17)
			K[34] = (0.0 + r3)
			K[13] = (0.0 + r10)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = K[16]
			r6 = K[21]
			r7 = px
			r8 = py
			r9 = pz
			r10 = fma(0.5, 0, r7)
			r7 = fma(0.5, 0, r8)
			r8 = (K[11] * r7)
			r7 = (K[23] * r10)
			r10 = (K[32] * r9)
			r9 = (r8 * K[25])
			r11 = (r8 * K[27])
			r12 = (r8 * K[30])
			r13 = fma(r7, K[37], r9)
			r9 = (0.0 * r8)
			r8 = fma(r7, K[14], r11)
			r11 = fma(K[33], r10, r13)
			r13 = fma(r7, K[15], r12)
			r12 = fma(K[36], r10, r8)
			r8 = (0.0 + r11)
			r11 = fma(0.0, r7, r9)
			r7 = (0.0 + r12)
			r12 = fma(K[12], r10, r13)
			r13 = (r8 * K[9])
			r9 = (r8 * K[29])
			r14 = (r8 * K[31])
			r8 = fma(0.0, r10, r11)
			r11 = (0.0 + r12)
			r12 = fma(r7, K[28], r13)
			r13 = fma(r7, K[21], r14)
			r14 = (r8 + 1.0)
			r8 = fma(r11, K[22], r12)
			r12 = fma(r7, K[17], r9)
			r9 = fma(r11, K[19], r13)
			r13 = fma(K[10], r14, r8)
			r8 = fma(r11, K[24], r12)
			r11 = fma(K[18], r14, r9)
			r9 = (K[26] + r13)
			r12 = fma(K[20], r14, r8)
			r8 = (K[7] + r11)
			r14 = (r9 * r9)
			r7 = (K[35] + r12)
			r10 = fma(r8, r8, r14)
			r14 = fma(r7, r7, r10)
			r10 = sqrt(r14)
			r15 = (r10 > 0.0)
			r10 = r7
			r16 = r13
			r17 = r11
			r18 = r12
			if r15 then
				r15 = (K[13] * K[13])
				r19 = (K[34] + 9.99999997E-07)
				r20 = (0.0 < D[2][4])
				r21 = fma(K[8], K[8], r15)
				r15 = fma(r19, r19, r21)
				r21 = rsq(r14)
				if r20 then
					r5 = K[8]
				end
				r14 = sqrt(r15)
				r22 = r5
				if r20 then
					r6 = r19
				end
				r5 = (r7 * r21)
				r7 = (r9 * r21)
				r9 = (r8 * r21)
				r8 = r6
				if r20 then
					r10 = K[13]
				end
				r6 = (r14 > 0.0)
				r14 = r10
				if (not r20) then
					r20 = (K[13] * K[13])
					r10 = A.LocalVecAttr[1]
					r21 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[8], K[8], r20)
					r20 = fma(r19, r19, r24)
					r24 = rsq(r20)
					r20 = (r10 * r10)
					r10 = (K[13] * r24)
					r25 = fma(r21, r21, r20)
					r20 = (K[8] * r24)
					r21 = fma(r23, r23, r25)
					r23 = (r19 * r24)
					r24 = sqrt(r21)
					r21 = (r20 * r24)
					r20 = (r10 * r24)
					r10 = (r23 * r24)
					r14 = r20
					r22 = r21
					r8 = r10
				end
				if r6 then
					r6 = rsq(r15)
					r15 = (K[13] * r6)
					r10 = (K[8] * r6)
					r21 = (r19 * r6)
					r6 = (r15 * r7)
					r7 = fma(r10, r9, r6)
					r9 = (r14 * 0.25)
					r14 = fma(r21, r5, r7)
					r5 = (r22 * 0.25)
					r22 = (r8 * 0.25)
					r8 = fma(r14, r9, r13)
					r9 = fma(r14, r5, r11)
					r11 = fma(r14, r22, r12)
					r16 = r8
					r17 = r9
					r18 = r11
				end
			end
			r11 = (r16 * W[11][1])
			r9 = fma(r17, W[11][2], r11)
			r11 = (r16 * W[10][1])
			r8 = fma(r17, W[10][2], r11)
			r11 = (r16 * W[9][1])
			r12 = (r16 * W[8][1])
			r16 = fma(r17, W[9][2], r11)
			r11 = fma(r17, W[8][2], r12)
			r12 = fma(r18, W[10][3], r8)
			r8 = fma(r18, W[11][3], r9)
			r9 = fma(r18, W[9][3], r16)
			r16 = fma(r18, W[8][3], r11)
			r11 = (r8 + W[11][4])
			r8 = (r12 + W[10][4])
			r12 = (r9 + W[9][4])
			r9 = (r16 + W[8][4])
			r2 = r9
			r4 = r12
			r1 = r8
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

