-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_bullet__vortex_01.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r4)
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r7)
			r9 = (r5 > 0.0)
			r5 = sqrt(r8)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = mn(0.0, r6)
			if r9 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = (r5 > 0.0)
			r5 = r4
			if r10 then
				r4 = rsq(r7)
				r7 = r4
			else
				r7 = 0
			end
			r4 = (r11 + (-0.0))
			r11 = clamp(r4, 0.0, 1.0)
			r4 = r7
			if (not r9) then
				r5 = 0
			end
			K[14] = r5
			if (not r10) then
				r4 = 0
			end
			K[12] = r4
			if r12 then
				r7 = rsq(r8)
				r8 = r7
			else
				r8 = 0
			end
			r7 = r8
			if r9 then
				r8 = (r5 * D[8][1])
				K[30] = r8
			else
				K[30] = 0
			end
			if r9 then
				r8 = (r5 * D[9][1])
				K[19] = r8
			else
				K[19] = 0
			end
			if r10 then
				r8 = (r4 * D[8][2])
				r13 = r8
			else
				r13 = 0
			end
			K[26] = r13
			if r10 then
				r13 = (r4 * D[9][2])
				r8 = r13
			else
				r8 = 0
			end
			r13 = (r11 + r2)
			K[20] = r8
			if r9 then
				r9 = (r5 * D[10][1])
				K[14] = r9
			end
			if r10 then
				r9 = (r4 * D[10][2])
				K[12] = r9
			end
			if (not r10) then
				K[20] = 0
			end
			if (not r10) then
				K[26] = 0
			end
			if (not r12) then
				r7 = 0
			end
			K[17] = r7
			if r12 then
				r10 = (r7 * D[8][3])
				K[13] = r10
			else
				K[13] = 0
			end
			if r12 then
				r10 = (r7 * D[9][3])
				K[7] = r10
			else
				K[7] = 0
			end
			if r12 then
				r12 = (r7 * D[10][3])
				K[17] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r7 = A.RandomAttr[3]
			r10 = (r6 * 2.0)
			r9 = floor(r10)
			r10 = (r7 * 2.0)
			r4 = floor(r10)
			r10 = (r9 > 0.0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.2800000011920929))
			r8 = (r9 < 0.0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = (r3 + 0)
			r11 = (r3 + (-0.4699999988079071))
			r2 = fma(r10, 1.6315786666817247, 2.6500000953674316)
			r14 = (0.0 - r9)
			r9 = (r5 + r14)
			r14 = fma(r10, 1.6315786666817247, 2.6500000953674316)
			r5 = fma(r10, 1.6315786666817247, 2.6500000953674316)
			r10 = (r3 >= 0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.63999998569488525))
			r16 = (r3 + (-0.81000000238418579))
			r17 = (r3 >= 0.2800000011920929)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r8, 0, 2.6500000953674316)
			r19 = fma(r8, 0, 2.6500000953674316)
			r20 = fma(r8, 0, 2.6500000953674316)
			r8 = (r4 > 0.0)
			r21 = (r8 and 1.0 or 0.0)
			r8 = fma(3.5882349538142857, r11, 2.9600000381469727)
			r22 = fma(3.5882349538142857, r11, 2.9600000381469727)
			r23 = fma(3.5882349538142857, r11, 2.9600000381469727)
			r11 = fma(r15, (-2.6500000953674316), 2.6500000953674316)
			r24 = fma(r15, (-2.6500000953674316), 2.6500000953674316)
			r25 = fma(r15, (-2.6500000953674316), 2.6500000953674316)
			r26 = fma(5.4705880909230205, r10, 3.5699999332427979)
			r27 = (r4 < 0.0)
			r4 = (r27 and 1.0 or 0.0)
			r27 = fma(5.4705880909230205, r10, 3.5699999332427979)
			r28 = fma(5.4705880909230205, r10, 3.5699999332427979)
			r10 = fma(2.0526309019971007, r16, 4.5)
			r29 = (0.0 - r18)
			r30 = fma(r15, r29, r15)
			r29 = (r6 + r12)
			r15 = (r12 + r7)
			r31 = (r6 + r7)
			r32 = (r12 * 2.0)
			r33 = fma(2.0526309019971007, r16, 4.5)
			r34 = floor(r32)
			r32 = fma(2.0526309019971007, r16, 4.5)
			r16 = (0.0 - r4)
			r4 = (r21 + r16)
			r21 = fma(r17, r30, r11)
			r17 = fma(r29, 0.5, (-0.5))
			r29 = fma(r15, 0.5, (-0.5))
			r15 = fma(r31, 0.5, (-0.5))
			r31 = (r3 >= 0.4699999988079071)
			r11 = (r31 and 1.0 or 0.0)
			r31 = (r17 * 0)
			r17 = (r29 * 0)
			r29 = (r15 * 0)
			r15 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = (0.0 - r11)
			r37 = fma(r18, r36, r18)
			r36 = (r34 > 0.0)
			r18 = (r36 and 1.0 or 0.0)
			r36 = fma(r20, r30, r25)
			r25 = (r34 < 0.0)
			r34 = (r25 and 1.0 or 0.0)
			r25 = fma(r19, r30, r24)
			r24 = fma(r31, 2.0, 0)
			r31 = (r3 >= 0.63999998569488525)
			r19 = (r31 and 1.0 or 0.0)
			r31 = fma(r17, 2.0, 0)
			r17 = (0.0 - r34)
			r34 = (r18 + r17)
			r18 = fma(r5, r37, r36)
			r5 = (r4 * 0)
			r4 = fma(r29, 2.0, 0)
			r29 = (0.0 - r19)
			r36 = fma(r11, r29, r11)
			r11 = (r9 * 0)
			r9 = (r34 * 0)
			r34 = fma(r14, r37, r25)
			r14 = (r3 >= 0.81000000238418579)
			r25 = (r14 and 1.0 or 0.0)
			r14 = fma(r2, r37, r21)
			r37 = fma(r23, r36, r18)
			r23 = (r24 * r9)
			r18 = (r31 * r5)
			r21 = (r4 * r11)
			r2 = (r9 * r15)
			r9 = (r5 * r16)
			r5 = fma(r22, r36, r34)
			r22 = A.ScaleAttr[2]
			r34 = (r11 * r35)
			r11 = (0.0 - r25)
			r29 = fma(r19, r11, r19)
			r19 = fma(r8, r36, r14)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = fma(r21, (-2.0), r4)
			r21 = fma(r2, (-2.0), r15)
			r15 = fma(r9, (-2.0), r16)
			r16 = fma(r23, (-2.0), r24)
			r24 = fma(r18, (-2.0), r31)
			r31 = fma(r34, (-2.0), r35)
			r35 = (r6 + (-0.5))
			r6 = (r7 + (-0.5))
			r7 = fma(r27, r29, r5)
			r5 = fma(r26, r29, r19)
			r26 = A.ScaleAttr[3]
			r19 = (0.0 - r3)
			r27 = fma(r25, r19, r25)
			r19 = (r12 + (-0.5))
			r12 = fma(r35, 0.52359879016876221, r21)
			r35 = fma(r6, 0.52359879016876221, r31)
			r31 = fma(r33, r27, r5)
			r33 = fma(r28, r29, r37)
			r37 = fma(r32, r27, r7)
			r7 = fma(r19, 6.2831854820251465, r15)
			r19 = fma(r16, r1, r12)
			r12 = fma(r14, r1, r35)
			r14 = fma(r10, r27, r33)
			r33 = fma(r3, 4.8899998664855957, r37)
			r37 = A.ScaleAttr[4]
			r27 = fma(r24, r1, r7)
			r7 = fma(r3, 4.8899998664855957, r31)
			r31 = sin(r19)
			r24 = cos(r19)
			r19 = fma(r3, 4.8899998664855957, r14)
			r3 = A.LocalVecAttr[1]
			r14 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r35 = (r33 * r22)
			r22 = cos(r12)
			r33 = (r1 + D[2][4])
			r1 = sin(r12)
			r12 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			K[28] = sin(r27)
			K[21] = (r35 * D[3][3])
			r35 = (r13 * r7)
			r13 = cos(r27)
			r27 = (r19 * r26)
			r26 = (r31 * r22)
			r19 = (r1 * r24)
			K[9] = (r35 * D[3][2])
			r35 = (r22 * r24)
			r7 = (r31 * r1)
			r32 = (0.0 - r19)
			K[25] = fma(K[28], r26, r32)
			r32 = ((-0.074000599547213899) * r33)
			r29 = exp2(r32)
			r32 = fma(r29, (-19.495720694526682), 19.495720694526682)
			r29 = (0.0 - r32)
			r32 = (r29 + r33)
			r29 = (r32 * 19.999995231629555)
			r32 = (r29 * 0.0010000000474974513)
			r29 = (r32 * 0)
			r28 = (r32 * 1)
			r5 = (r32 * 0)
			r32 = ((-0.074000599547213899) * r33)
			r33 = exp2(r32)
			r32 = fma(r33, (-19.999995231629555), 19.999995231629555)
			K[23] = (r22 * r13)
			K[22] = (r27 * D[3][4])
			K[27] = fma(K[28], r7, r35)
			r27 = fma(r32, r3, r29)
			r3 = fma(r32, r14, r28)
			r14 = fma(r32, r10, r5)
			K[29] = fma(K[28], r35, r7)
			K[10] = (r1 * r13)
			K[8] = (r31 * r13)
			r31 = fma(r3, r37, r16)
			r16 = (0.0 - r26)
			K[11] = fma(K[28], r19, r16)
			r16 = fma(r27, r37, r12)
			K[15] = (r24 * r13)
			r13 = (r16 * D[4][1])
			r24 = (r16 * D[6][1])
			r12 = fma(r14, r37, r15)
			r15 = (r16 * D[5][1])
			r16 = fma(r31, D[4][2], r13)
			r13 = fma(r31, D[5][2], r15)
			r15 = fma(r12, D[4][3], r16)
			r16 = fma(r31, D[6][2], r24)
			r24 = fma(r12, D[5][3], r13)
			K[24] = (r15 + D[4][4])
			r15 = fma(r12, D[6][3], r16)
			K[16] = (r24 + D[5][4])
			K[18] = (r15 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r8)
			r8 = (K[9] * r6)
			r6 = (r5 * K[25])
			r9 = (K[22] * r7)
			r7 = (r5 * K[27])
			r10 = fma(r8, K[23], r6)
			r6 = fma(r8, K[10], r7)
			r7 = fma(K[29], r9, r10)
			r10 = (r5 * K[8])
			r11 = (0.0 * r5)
			r5 = fma(K[11], r9, r6)
			r6 = (0.0 + r7)
			r7 = (0.0 - r8)
			r12 = fma(K[28], r7, r10)
			r10 = (0.0 + r5)
			r5 = (r6 * K[30])
			r7 = fma(0.0, r8, r11)
			r11 = fma(K[15], r9, r12)
			r12 = (r6 * K[19])
			r8 = fma(r10, K[26], r5)
			r5 = fma(0.0, r9, r7)
			r9 = (0.0 + r11)
			r11 = (r6 * K[14])
			r6 = fma(r10, K[20], r12)
			r12 = fma(r9, K[13], r8)
			r8 = (r5 + 1.0)
			r5 = fma(r10, K[12], r11)
			r10 = fma(r9, K[7], r6)
			r6 = fma(K[24], r8, r12)
			r12 = fma(r9, K[17], r5)
			r9 = fma(K[16], r8, r10)
			r10 = (r6 * W[0][1])
			r5 = (r6 * W[1][1])
			r11 = fma(K[18], r8, r12)
			r12 = (r6 * W[2][1])
			r8 = (r6 * W[9][1])
			r7 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r5)
			r5 = (r6 * W[3][1])
			r13 = fma(r9, W[2][2], r12)
			r12 = fma(r9, W[9][2], r8)
			r8 = fma(r11, W[0][3], r7)
			r7 = fma(r11, W[1][3], r10)
			r10 = fma(r9, W[3][2], r5)
			r5 = fma(r11, W[2][3], r13)
			r13 = fma(r11, W[9][3], r12)
			r12 = (r8 + W[0][4])
			r8 = (r7 + W[1][4])
			r7 = fma(r11, W[3][3], r10)
			r10 = (r5 + W[2][4])
			r5 = (r12 * W[7][1])
			r14 = (r12 * W[6][1])
			r12 = (r7 + W[3][4])
			r7 = (r10 + 0.2199999988079071)
			r10 = fma(r8, W[7][2], r5)
			r5 = fma(r8, W[6][2], r14)
			r14 = (r6 * W[11][1])
			r8 = (r6 * W[8][1])
			r6 = fma(r7, W[7][3], r10)
			r10 = fma(r7, W[6][3], r5)
			r5 = fma(r9, W[11][2], r14)
			r14 = fma(r9, W[8][2], r8)
			r9 = fma(r12, W[7][4], r6)
			r6 = fma(r12, W[6][4], r10)
			r10 = (1.0 / r9)
			r9 = fma(r11, W[11][3], r5)
			r5 = fma(r11, W[8][3], r14)
			r14 = (r9 + W[11][4])
			r9 = (r13 + W[9][4])
			r13 = (r5 + W[8][4])
			r5 = (r6 * r10)
			r6 = (r5 * r14)
			r3 = r13
			r4 = r9
			r1 = r6
			r2 = r14
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

