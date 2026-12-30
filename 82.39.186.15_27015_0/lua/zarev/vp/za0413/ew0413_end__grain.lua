-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_end__grain.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = A.EmtMat2Attr[4]
			r12 = A.EmtMat1Attr[1]
			r13 = A.EmtMat1Attr[2]
			r14 = A.EmtMat1Attr[3]
			r15 = A.EmtMat1Attr[4]
			r16 = A.EmtMat0Attr[1]
			r17 = A.EmtMat0Attr[2]
			r18 = A.EmtMat0Attr[3]
			r19 = A.EmtMat0Attr[4]
			r20 = (r4 * 2.0)
			r21 = (r3 >= 0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = floor(r20)
			r20 = A.RandomAttr[2]
			r23 = A.RandomAttr[3]
			r24 = (r8 * r5)
			r25 = (r12 * r5)
			r26 = (r16 * r5)
			r5 = fma(r9, r2, r24)
			r24 = fma(r13, r2, r25)
			r25 = fma(r17, r2, r26)
			r2 = (r20 * 2.0)
			r26 = floor(r2)
			r2 = fma(r10, r7, r5)
			r5 = (r3 + 0)
			r27 = fma(r14, r7, r24)
			r24 = (r23 * 2.0)
			r28 = floor(r24)
			r24 = (r21 < 0.0)
			r29 = (r24 and 1.0 or 0.0)
			r24 = fma(r18, r7, r25)
			r7 = (r21 > 0.0)
			r21 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.31000000238418579))
			r25 = (r26 < 0.0)
			r30 = (r25 and 1.0 or 0.0)
			r25 = (r3 + (-0.69999998807907104))
			r31 = (r26 > 0.0)
			r26 = (r31 and 1.0 or 0.0)
			r31 = fma(3.161290359794783, r5, 0)
			r32 = fma(3.161290359794783, r5, 0)
			r5 = (0.0 - r29)
			r29 = (r5 + r21)
			r5 = fma((-0.12820516347415009), r7, 0.98000001907348633)
			r21 = fma((-0.12820516347415009), r7, 0.98000001907348633)
			r7 = fma((-2.6999999254941969), r25, 0.93000000715255737)
			r33 = fma((-2.6999999254941969), r25, 0.93000000715255737)
			r25 = (0.0 - r30)
			r30 = (r25 + r26)
			K[17] = (r2 + r11)
			r2 = (r28 < 0.0)
			r11 = (r2 and 1.0 or 0.0)
			K[26] = (r27 + r15)
			r15 = (r28 > 0.0)
			r28 = (r15 and 1.0 or 0.0)
			r15 = (r20 + r23)
			r27 = (r3 >= 0.31000000238418579)
			r2 = (r27 and 1.0 or 0.0)
			r27 = fma(r22, 0, 0)
			r25 = (0.0 - r11)
			r11 = (r25 + r28)
			r28 = fma(r22, 0, 0)
			r25 = (r4 + r23)
			r26 = (r4 + r20)
			r34 = (0.0 - r22)
			r35 = fma(r2, r34, r22)
			r22 = fma(r15, 0.5, (-0.5))
			r15 = (r1 * (-0.014499555797527194))
			K[21] = (r24 + r19)
			r24 = fma(r25, 0.5, (-0.5))
			r25 = fma(r26, 0.5, (-0.5))
			r26 = fma(r31, r35, r28)
			r31 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r1 = (r3 >= 0.69999998807907104)
			r34 = (r1 and 1.0 or 0.0)
			r1 = (r22 * 0)
			r22 = (r24 * 0)
			r24 = fma(r32, r35, r27)
			r35 = (r3 >= 1)
			r3 = (r35 and 1.0 or 0.0)
			r35 = (r11 * 1)
			r11 = (0.0 - r34)
			r32 = fma(r2, r11, r2)
			r2 = (r30 * 1)
			r30 = (r25 * 0)
			r25 = fma(r1, 2.0, 0.087266460061073303)
			r1 = (0.0 - r3)
			r11 = fma(r34, r1, r34)
			r1 = fma(r5, r32, r26)
			r5 = (0.0 - K[21])
			r26 = (r5 + W[17][1])
			r5 = (r29 * 1)
			r29 = fma(r21, r32, r24)
			r21 = fma(r30, 2.0, 0.087266460061073303)
			r30 = exp2(r15)
			r15 = fma(r7, r11, r1)
			r7 = (0.0 - K[26])
			r1 = (r7 + W[17][2])
			r7 = (r26 * r26)
			r32 = (r5 * r19)
			r24 = fma(r33, r11, r29)
			r29 = (0.0 - K[17])
			r33 = (r29 + W[17][3])
			r29 = (r2 * r31)
			r11 = fma(r22, 2.0, 0.087266460061073303)
			r22 = fma(r1, r1, r7)
			r7 = fma(r32, (-2.0), r19)
			r19 = (r35 * r28)
			r32 = (r21 * r2)
			r2 = fma(r29, (-2.0), r31)
			r29 = A.ScaleAttr[2]
			r31 = (r11 * r5)
			r5 = fma(r33, r33, r22)
			r22 = (r23 + (-0.5))
			r23 = rsq(r5)
			r5 = fma(r19, (-2.0), r28)
			r19 = (r4 + (-0.5))
			r4 = fma(r32, (-2.0), r21)
			r21 = fma(r30, (-100.00009536752259), 100.00009536752259)
			r30 = fma(r31, (-2.0), r11)
			r11 = fma(r22, 6.2831854820251465, r7)
			r22 = (r25 * r35)
			r35 = (r20 + (-0.5))
			r20 = fma(r19, 6.2831854820251465, r2)
			r19 = fma(r3, 0.11999999731779099, r24)
			r24 = fma(r3, 0.11999999731779099, r15)
			r15 = fma(r30, r21, r11)
			K[9] = (r33 * r23)
			K[10] = (r26 * r23)
			K[11] = (r1 * r23)
			r1 = fma(r22, (-2.0), r25)
			r25 = fma(r35, 6.2831854820251465, r5)
			r35 = fma(r4, r21, r20)
			r20 = (0.0 - W[1][2])
			r4 = (K[9] * r20)
			r20 = (r19 * r29)
			r19 = (0.0 - W[1][3])
			r29 = (K[10] * r19)
			r19 = fma(r1, r21, r25)
			r25 = cos(r15)
			r1 = (0.0 - W[1][3])
			r21 = (0.0 - r4)
			r4 = fma(K[11], r1, r21)
			K[23] = (r20 * D[3][3])
			r20 = cos(r35)
			r21 = (0.0 - W[1][1])
			r1 = (K[11] * r21)
			r21 = (0.0 - W[1][1])
			r5 = (0.0 - r29)
			r29 = fma(K[9], r21, r5)
			r5 = sin(r15)
			r15 = (r4 * r4)
			r21 = (r6 * r24)
			r6 = sin(r35)
			r35 = (0.0 - W[1][2])
			r24 = (0.0 - r1)
			r1 = fma(K[10], r35, r24)
			r35 = fma(r29, r29, r15)
			r15 = sin(r19)
			K[16] = (r21 * D[3][2])
			r21 = cos(r19)
			r19 = fma(r1, r1, r35)
			r35 = rsq(r19)
			K[25] = (r25 * r20)
			K[24] = (0.0 - r5)
			r19 = (r6 * r15)
			r24 = (r20 * r21)
			K[30] = (r25 * r21)
			r22 = (r20 * r15)
			r20 = (r6 * r21)
			K[8] = (r25 * r6)
			K[7] = fma(r5, r24, r19)
			K[29] = (r29 * r35)
			K[28] = (r4 * r35)
			K[27] = (r1 * r35)
			r1 = (0.0 - r22)
			K[12] = fma(r5, r20, r1)
			r5 = (K[9] * K[29])
			r1 = (K[10] * K[27])
			r20 = (0.0 - r5)
			K[15] = fma(K[11], K[27], r20)
			r20 = (0.0 - r1)
			K[14] = fma(K[9], K[28], r20)
			r20 = (K[11] * K[28])
			r1 = (0.0 - r20)
			K[20] = fma(K[10], K[29], r1)
			r1 = A.LocalDiffAttr[1]
			r20 = A.LocalDiffAttr[2]
			r5 = A.LocalDiffAttr[3]
			r22 = (r1 * r8)
			r8 = (r1 * r12)
			r12 = (r1 * r16)
			r1 = fma(r20, r9, r22)
			r9 = fma(r20, r13, r8)
			r13 = fma(r20, r17, r12)
			r17 = fma(r5, r10, r1)
			r10 = fma(r5, r14, r9)
			K[19] = fma(r5, r18, r13)
			K[13] = (0.0 + r17)
			K[22] = (0.0 + r10)
			K[18] = (0.0 + K[19])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = K[26]
			r7 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[23] * r8)
			r8 = (K[16] * r7)
			r7 = (r9 * K[24])
			r6 = (r9 * K[25])
			r10 = fma(r8, K[30], r7)
			r7 = fma(r8, K[7], r6)
			r6 = (0.0 + r10)
			r10 = (r9 * K[8])
			r9 = (0.0 + r7)
			r7 = (K[28] * r6)
			r11 = fma(r8, K[12], r10)
			r8 = (K[27] * r6)
			r10 = fma(K[15], r9, r7)
			r7 = (K[29] * r6)
			r6 = (0.0 + r11)
			r11 = fma(K[14], r9, r7)
			r7 = fma(K[10], r6, r10)
			r10 = fma(K[20], r9, r8)
			r8 = fma(K[11], r6, r11)
			r11 = (0.0 + r7)
			r7 = fma(K[9], r6, r10)
			r10 = (0.0 + r8)
			r8 = (r11 * r11)
			r6 = (0.0 + r7)
			r7 = fma(r10, r10, r8)
			r8 = fma(r6, r6, r7)
			r7 = sqrt(r8)
			r9 = (K[26] + r10)
			r12 = (K[17] + r6)
			r13 = (r7 > 0.0)
			r7 = (K[21] + r11)
			r14 = K[19]
			r15 = r7
			r16 = r9
			r17 = r12
			if r13 then
				r13 = (K[18] * K[18])
				r18 = rsq(r8)
				r8 = (K[13] + 9.99999997E-07)
				r19 = (0.0 < D[2][4])
				r20 = fma(K[22], K[22], r13)
				r13 = fma(r8, r8, r20)
				r21 = (r11 * r18)
				r11 = sqrt(r13)
				r22 = (r10 * r18)
				r10 = (r6 * r18)
				r18 = r20
				if r19 then
					r18 = K[18]
				end
				r20 = r18
				if r19 then
					r5 = K[22]
				end
				r18 = r5
				if r19 then
					r14 = r8
				end
				r5 = (r11 > 0.0)
				r11 = r14
				if (not r19) then
					r19 = (K[18] * K[18])
					r14 = A.LocalVecAttr[1]
					r6 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[22], K[22], r19)
					r19 = fma(r8, r8, r24)
					r24 = rsq(r19)
					r19 = (r14 * r14)
					r14 = (K[18] * r24)
					r25 = fma(r6, r6, r19)
					r19 = (K[22] * r24)
					r6 = fma(r23, r23, r25)
					r23 = (r8 * r24)
					r24 = sqrt(r6)
					r6 = (r19 * r24)
					r19 = (r14 * r24)
					r14 = (r23 * r24)
					r20 = r19
					r11 = r14
					r18 = r6
				end
				if r5 then
					r5 = (r20 * 2)
					r20 = rsq(r13)
					r13 = (K[18] * r20)
					r6 = (K[22] * r20)
					r14 = (r8 * r20)
					r20 = (r11 * 2)
					r11 = (r13 * r21)
					r21 = fma(r6, r22, r11)
					r6 = fma(r14, r10, r21)
					r14 = (r18 * 2)
					r18 = fma(r6, r5, r7)
					r5 = fma(r6, r14, r9)
					r14 = fma(r6, r20, r12)
					r15 = r18
					r16 = r5
					r17 = r14
				end
			end
			r14 = (r15 * W[1][1])
			r5 = (r15 * W[0][1])
			r18 = fma(r16, W[1][2], r14)
			r14 = fma(r16, W[0][2], r5)
			r5 = fma(r17, W[0][3], r14)
			r14 = (r5 + W[0][4])
			r5 = fma(r17, W[1][3], r18)
			r18 = (r14 * W[7][1])
			r12 = (r14 * W[6][1])
			r14 = (r5 + W[1][4])
			r5 = (r15 * W[2][1])
			r6 = fma(r14, W[7][2], r18)
			r18 = fma(r14, W[6][2], r12)
			r14 = fma(r16, W[2][2], r5)
			r5 = fma(r17, W[2][3], r14)
			r14 = (r15 * W[3][1])
			r12 = (r5 + W[2][4])
			r5 = fma(r16, W[3][2], r14)
			r14 = (r12 + 0.10000000149011612)
			r12 = fma(r17, W[3][3], r5)
			r5 = fma(r14, W[7][3], r6)
			r6 = fma(r14, W[6][3], r18)
			r14 = (r12 + W[3][4])
			r12 = fma(r14, W[7][4], r5)
			r5 = fma(r14, W[6][4], r6)
			r6 = (1.0 / r12)
			r12 = (r5 * r6)
			r6 = (r15 * W[9][1])
			r5 = (r15 * W[8][1])
			r14 = (r15 * W[11][1])
			r15 = fma(r16, W[9][2], r6)
			r6 = fma(r16, W[8][2], r5)
			r5 = fma(r16, W[11][2], r14)
			r16 = fma(r17, W[9][3], r15)
			r15 = fma(r17, W[11][3], r5)
			r5 = fma(r17, W[8][3], r6)
			r6 = (r15 + W[11][4])
			r15 = (r16 + W[9][4])
			r16 = (r5 + W[8][4])
			r5 = (r12 * r6)
			r4 = r16
			r3 = r15
			r1 = r5
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

