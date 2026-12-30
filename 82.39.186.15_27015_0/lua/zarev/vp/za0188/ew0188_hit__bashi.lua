-- oink.industries
-- lua source: lua/zarev/vp/za0188/ew0188_hit__bashi.lua
local H = ...
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r1 < 0.0010000000474974513)
			r12 = A.EmtMat0Attr[1]
			r13 = A.EmtMat0Attr[2]
			r14 = A.EmtMat0Attr[3]
			r15 = A.EmtMat1Attr[1]
			r16 = A.EmtMat1Attr[2]
			r17 = A.EmtMat1Attr[3]
			r18 = (r7 * (-0.15200313166341733))
			r19 = exp2(r18)
			r18 = fma((-9.4912190572137671), r19, 9.4912190572137671)
			r19 = (0.0 - r18)
			r18 = (r7 + r19)
			r19 = (r18 * 9.9999976158147774)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = (r7 * (-0.15200313166341733))
			r7 = exp2(r18)
			r18 = fma(r7, (-9.9999976158147774), 9.9999976158147774)
			r7 = fma(r18, r5, r19)
			r19 = fma(r18, r2, r20)
			r20 = fma(r18, r6, r21)
			r18 = (r1 * (-0.15200313166341733))
			r21 = exp2(r18)
			r18 = fma((-9.4912190572137671), r21, 9.4912190572137671)
			r21 = (0.0 - r18)
			r18 = (r1 + r21)
			r21 = (r18 * 9.9999976158147774)
			r18 = (r21 * 0)
			r21 = (r18 * 0)
			r22 = (r18 * (-1))
			r23 = (r18 * 0)
			r18 = (r1 * (-0.15200313166341733))
			r1 = exp2(r18)
			r18 = fma(r1, (-9.9999976158147774), 9.9999976158147774)
			r1 = fma(r18, r5, r21)
			r21 = fma(r18, r2, r22)
			r22 = fma(r18, r6, r23)
			r23 = r1
			r1 = r21
			r21 = r22
			if r11 then
				r11 = (r5 * r5)
				r22 = fma(r2, r2, r11)
				r11 = fma(r6, r6, r22)
				r22 = rsq(r11)
				r11 = (r22 * r5)
				r5 = (r22 * r2)
				r2 = (r22 * r6)
				r6 = fma(r11, (-0.0010000000474974513), r7)
				r11 = fma(r5, (-0.0010000000474974513), r19)
				r5 = fma(r2, (-0.0010000000474974513), r20)
				r23 = r6
				r1 = r11
				r21 = r5
			end
			r5 = (0.0 - r23)
			r23 = (r7 + r5)
			r5 = (0.0 - r1)
			r1 = (r19 + r5)
			r5 = (0.0 - r21)
			r21 = (r20 + r5)
			r5 = (r23 * r8)
			r11 = (r23 * r12)
			r6 = (r23 * r15)
			r23 = (r3 + 0)
			r2 = fma(r1, r9, r5)
			r5 = fma(r1, r13, r11)
			r11 = fma(r1, r16, r6)
			r1 = (r3 >= 0)
			r6 = (r1 and 1.0 or 0.0)
			r1 = fma(r21, r10, r2)
			r2 = fma(r21, r14, r5)
			r5 = fma(r21, r17, r11)
			r11 = (0.0 + r2)
			r2 = (0.0 + r5)
			r5 = (0.0 + r1)
			r1 = fma(r6, (-0.46869000792503357), 0.46869000792503357)
			r21 = (r11 * r11)
			r22 = (r3 >= 0.36000001430511475)
			r18 = (r22 and 1.0 or 0.0)
			r22 = fma(r6, (-0.46869000792503357), 0.46869000792503357)
			r24 = fma(r2, r2, r21)
			r21 = fma(r6, (-0.46869000792503357), 0.46869000792503357)
			r25 = (0.0 - r18)
			r26 = fma(r6, r25, r6)
			r6 = A.ScaleAttr[4]
			r25 = fma(r23, 4.2459997006522405, 0.46869000792503357)
			r27 = fma(r5, r5, r24)
			r24 = sqrt(r27)
			r27 = (r3 >= 0.50999999046325684)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(r25, r26, r1)
			r1 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r30 = (r3 + (-0.36000001430511475))
			r31 = fma(r23, 4.2459997006522405, 0.46869000792503357)
			r32 = (0.0 - r28)
			r33 = fma(r18, r32, r18)
			r18 = fma(3.2831999910990382, r30, 1.997249960899353)
			r32 = (r24 < 0.0010000000474974513)
			r24 = fma(r23, 4.2459997006522405, 0.46869000792503357)
			r23 = (r3 >= 1)
			r34 = (r23 and 1.0 or 0.0)
			r23 = fma(r31, r26, r22)
			r22 = fma(r18, r33, r27)
			r18 = (r3 + (-0.50999999046325684))
			r3 = r11
			r11 = r2
			r2 = r5
			if r32 then
				r32 = (r7 * r8)
				r5 = (r7 * r15)
				r27 = (r7 * r12)
				r31 = fma(r19, r9, r32)
				r32 = fma(r19, r16, r5)
				r5 = fma(r19, r13, r27)
				r27 = fma(r20, r10, r31)
				r31 = fma(r20, r17, r32)
				r32 = fma(r20, r14, r5)
				r5 = (0.0 + r27)
				r27 = (0.0 + r31)
				r31 = (0.0 + r32)
				r3 = r31
				r11 = r27
				r2 = r5
			end
			r5 = (r3 * r3)
			r27 = (0.0 - r34)
			r31 = fma(r28, r27, r28)
			r27 = fma(r18, (-5.0655710874477968), 2.4897298812866211)
			r28 = fma(3.2831999910990382, r30, 1.997249960899353)
			r32 = fma(3.2831999910990382, r30, 1.997249960899353)
			r30 = fma(r24, r26, r21)
			r26 = A.EmtMat0Attr[4]
			r24 = fma(r11, r11, r5)
			r5 = A.EmtMat1Attr[4]
			r21 = fma(r27, r31, r22)
			r22 = fma(r7, r6, r1)
			r1 = fma(r32, r33, r30)
			r32 = fma(r2, r2, r24)
			r24 = fma(r34, 0.0076000001281499863, r21)
			r21 = rsq(r32)
			r32 = fma(r19, r6, r25)
			r19 = A.ScaleAttr[2]
			r25 = (r22 * r12)
			r12 = (r22 * r15)
			r15 = fma(r20, r6, r29)
			r6 = A.EmtMat2Attr[4]
			r20 = (r22 * r8)
			r8 = fma(r32, r13, r25)
			r25 = fma(r32, r16, r12)
			r16 = fma(r18, (-5.0655710874477968), 2.4897298812866211)
			r12 = (r4 * r24)
			r4 = fma(r18, (-5.0655710874477968), 2.4897298812866211)
			K[20] = (r21 * r11)
			K[21] = (r21 * r2)
			r2 = fma(r15, r14, r8)
			K[19] = (r21 * r3)
			r3 = fma(r28, r33, r23)
			r28 = fma(r32, r9, r20)
			r32 = (0.0 - W[16][3])
			r20 = (K[20] * r32)
			r32 = (0.0 - W[16][1])
			r9 = (K[21] * r32)
			r32 = fma(r15, r17, r25)
			K[13] = (r2 + r26)
			r26 = (0.0 - W[16][2])
			r2 = (K[19] * r26)
			r26 = fma(r4, r31, r1)
			r4 = A.ScaleAttr[3]
			r1 = (0.0 - W[16][2])
			r17 = (0.0 - r20)
			r20 = fma(K[21], r1, r17)
			r1 = (0.0 - W[16][3])
			r17 = (0.0 - r9)
			r9 = fma(K[19], r1, r17)
			r1 = fma(r16, r31, r3)
			K[16] = (r32 + r5)
			r5 = (0.0 - W[16][1])
			r32 = (0.0 - r2)
			r2 = fma(K[20], r5, r32)
			r5 = fma(r15, r10, r28)
			r10 = (r20 * r20)
			r28 = (0.0 - W[17][1])
			r15 = (K[13] + r28)
			r28 = fma(r34, 0.0076000001281499863, r1)
			r1 = fma(r34, 0.0076000001281499863, r26)
			r26 = fma(r9, r9, r10)
			K[8] = (r5 + r6)
			r6 = (r28 * r19)
			r19 = (0.0 - W[17][2])
			r28 = (K[16] + r19)
			r19 = (r15 * r15)
			r15 = fma(r2, r2, r26)
			r26 = rsq(r15)
			K[22] = (r6 * D[3][3])
			K[7] = (r12 * D[3][2])
			r12 = fma(r28, r28, r19)
			r19 = (0.0 - W[17][3])
			r28 = (K[8] + r19)
			r19 = (r1 * r4)
			r1 = fma(r28, r28, r12)
			K[15] = (r19 * D[3][4])
			r19 = sqrt(r1)
			K[9] = (r2 * r26)
			K[10] = (r9 * r26)
			K[12] = (r20 * r26)
			r20 = (K[20] * K[9])
			r26 = (K[19] * K[10])
			r9 = (K[21] * K[12])
			r2 = (0.0 - r20)
			K[14] = fma(K[21], K[10], r2)
			r2 = mn(r19, 6)
			r19 = (0.0 - r26)
			K[18] = fma(K[20], K[12], r19)
			r19 = (0.0 - r9)
			K[11] = fma(K[19], K[9], r19)
			K[17] = (r2 * 0.16666666666666666)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0.30000001192092896, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[22] * r8)
			r8 = (K[7] * r6)
			r6 = (K[19] * r5)
			r9 = (K[20] * r5)
			r10 = (K[15] * r7)
			r7 = (K[21] * r5)
			r5 = fma(K[12], r8, r6)
			r6 = fma(K[10], r8, r9)
			r9 = fma(K[14], r10, r5)
			r5 = fma(K[9], r8, r7)
			r8 = fma(K[11], r10, r6)
			r6 = (0.0 + r9)
			r9 = fma(K[18], r10, r5)
			r5 = (0.0 + r8)
			r8 = fma(K[17], r6, K[13])
			r6 = (0.0 + r9)
			r9 = fma(K[17], r5, K[16])
			r5 = (r8 * W[0][1])
			r10 = fma(K[17], r6, K[8])
			r6 = (r8 * W[2][1])
			r7 = (r8 * W[1][1])
			r11 = fma(r9, W[0][2], r5)
			r5 = fma(r9, W[2][2], r6)
			r6 = fma(r9, W[1][2], r7)
			r7 = fma(r10, W[0][3], r11)
			r11 = (r8 * W[3][1])
			r12 = fma(r10, W[2][3], r5)
			r5 = fma(r10, W[1][3], r6)
			r6 = (r7 + W[0][4])
			r7 = fma(r9, W[3][2], r11)
			r11 = (r12 + W[2][4])
			r12 = (r5 + W[1][4])
			r5 = (r8 * W[11][1])
			r13 = (r6 * W[7][1])
			r14 = (r6 * W[6][1])
			r6 = fma(r10, W[3][3], r7)
			r7 = (r11 + (-0.5))
			r11 = (r8 * W[9][1])
			r15 = fma(r12, W[7][2], r13)
			r13 = fma(r12, W[6][2], r14)
			r12 = (r6 + W[3][4])
			r6 = (r8 * W[8][1])
			r8 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[9][2], r11)
			r11 = fma(r7, W[7][3], r15)
			r15 = fma(r7, W[6][3], r13)
			r13 = fma(r9, W[8][2], r6)
			r6 = fma(r12, W[7][4], r11)
			r11 = fma(r12, W[6][4], r15)
			r12 = (1.0 / r6)
			r6 = fma(r10, W[11][3], r8)
			r8 = fma(r10, W[9][3], r5)
			r5 = fma(r10, W[8][3], r13)
			r13 = (r6 + W[11][4])
			r6 = (r11 * r12)
			r12 = (r8 + W[9][4])
			r8 = (r5 + W[8][4])
			r5 = (r6 * r13)
			r4 = r8
			r2 = r12
			r1 = r5
			r3 = r13
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

