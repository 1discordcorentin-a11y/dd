-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_muzzle__ring.lua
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = A.RandomAttr[1]
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r10 = (r7 > 0.0)
			r7 = sqrt(r9)
			r11 = (r5 > 0.0)
			r5 = mn(0.0, r6)
			r12 = D[10][3]
			if r10 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r7 > 0.0)
			r7 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r7 = 0
			end
			K[19] = r7
			r8 = (r5 + (-0.0))
			r5 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r2 = 0
			end
			K[13] = r2
			if r13 then
				r8 = rsq(r9)
				r12 = r8
			end
			r8 = r12
			if r10 then
				r12 = (r7 * D[8][1])
				K[23] = r12
			else
				K[23] = 0
			end
			if r10 then
				r12 = (r7 * D[9][1])
				K[14] = r12
			else
				K[14] = 0
			end
			if r11 then
				r12 = (r2 * D[8][2])
				r9 = r12
			else
				r9 = 0
			end
			K[10] = r9
			if r11 then
				r9 = (r2 * D[9][2])
				r12 = r9
			else
				r12 = 0
			end
			r9 = (r5 + r4)
			K[20] = r12
			if r10 then
				r10 = (r7 * D[10][1])
				K[19] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[13] = r10
			end
			if (not r11) then
				K[20] = 0
			end
			if (not r11) then
				K[10] = 0
			end
			if (not r13) then
				r8 = 0
			end
			K[17] = r8
			if r13 then
				r11 = (r8 * D[8][3])
				K[28] = r11
			else
				K[28] = 0
			end
			if r13 then
				r11 = (r8 * D[9][3])
				K[7] = r11
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r8 * D[10][3])
				K[17] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[3]
			r8 = A.RandomAttr[2]
			r11 = (r6 * 2.0)
			r10 = floor(r11)
			r11 = (r13 * 2.0)
			r2 = floor(r11)
			r11 = (r10 < 0.0)
			r7 = (r11 and 1.0 or 0.0)
			r11 = (r8 * 2.0)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = floor(r11)
			r11 = (r3 + 0)
			r4 = (r3 + (-0.10999999940395355))
			r5 = (0.0 - r7)
			r7 = (r5 + r10)
			r10 = (r3 + (-0.20999999344348907))
			r5 = fma(r11, 6.7272728504228203, 1.1100000143051147)
			r14 = fma(r11, 6.7272728504228203, 1.1100000143051147)
			r15 = fma(4.4999995529651375, r4, 1.8500000238418579)
			r16 = fma(r11, 6.7272728504228203, 1.1100000143051147)
			r11 = (r3 + (-0.34999999403953552))
			r17 = (r3 + (-0.61000001430511475))
			r18 = (r2 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(4.4999995529651375, r4, 1.8500000238418579)
			r20 = (r2 > 0.0)
			r2 = (r20 and 1.0 or 0.0)
			r20 = fma(4.4999995529651375, r4, 1.8500000238418579)
			r4 = fma(0.57692248175840111, r11, 2.6500000953674316)
			r21 = fma(2.5000010111502196, r10, 2.2999999523162842)
			r22 = (r12 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(2.5000010111502196, r10, 2.2999999523162842)
			r24 = (r12 > 0.0)
			r12 = (r24 and 1.0 or 0.0)
			r24 = fma(0.51282065389660036, r17, 2.7999999523162842)
			r25 = fma(2.5000010111502196, r10, 2.2999999523162842)
			r10 = fma(0.57692248175840111, r11, 2.6500000953674316)
			r26 = fma(0.51282065389660036, r17, 2.7999999523162842)
			r27 = fma(0.51282065389660036, r17, 2.7999999523162842)
			r17 = (0.0 - r19)
			r19 = (r17 + r2)
			r17 = (r6 + r8)
			r2 = (r8 + r13)
			r28 = (r6 + r13)
			r29 = fma(0.57692248175840111, r11, 2.6500000953674316)
			r11 = (r3 >= 0)
			r30 = (r11 and 1.0 or 0.0)
			r11 = fma(r17, 0.5, (-0.5))
			r17 = fma(r2, 0.5, (-0.5))
			r2 = fma(r28, 0.5, (-0.5))
			r28 = (r11 * 0)
			r11 = (r17 * 0)
			r17 = (r2 * 0)
			r2 = (r3 >= 0.10999999940395355)
			r31 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r23)
			r23 = (r2 + r12)
			r12 = fma(r28, 2.0, 0)
			r28 = fma(r11, 2.0, 0)
			r11 = fma(r17, 2.0, 0)
			r17 = fma(r30, (-1.1100000143051147), 1.1100000143051147)
			r2 = fma(r30, (-1.1100000143051147), 1.1100000143051147)
			r32 = fma(r30, (-1.1100000143051147), 1.1100000143051147)
			r33 = (0.0 - r31)
			r34 = fma(r30, r33, r30)
			r33 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = (r3 >= 0.20999999344348907)
			r37 = (r36 and 1.0 or 0.0)
			r36 = (r19 * 0)
			r19 = (r7 * 1)
			r7 = fma(r5, r34, r17)
			r17 = (0.0 - r37)
			r5 = fma(r31, r17, r31)
			r17 = fma(r14, r34, r2)
			r2 = (r3 >= 0.34999999403953552)
			r14 = (r2 and 1.0 or 0.0)
			r2 = fma(r16, r34, r32)
			r34 = A.ScaleAttr[2]
			r32 = (r23 * 0)
			r23 = (r28 * r36)
			r16 = fma(r18, r5, r7)
			r7 = fma(r15, r5, r17)
			r17 = (0.0 - r14)
			r15 = fma(r37, r17, r37)
			r37 = (r3 >= 0.61000001430511475)
			r17 = (r37 and 1.0 or 0.0)
			r37 = fma(r20, r5, r2)
			r5 = (r12 * r32)
			r20 = fma(r21, r15, r16)
			r21 = fma(r22, r15, r7)
			r7 = (r11 * r19)
			r22 = (r32 * r33)
			r32 = (r36 * r30)
			r36 = (0.0 - r17)
			r16 = fma(r14, r36, r14)
			r36 = fma(r25, r15, r37)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (r19 * r35)
			r19 = fma(r23, (-2.0), r28)
			r28 = fma(r22, (-2.0), r33)
			r33 = fma(r32, (-2.0), r30)
			r32 = (r6 + (-0.5))
			r6 = fma(r10, r16, r20)
			r10 = fma(r29, r16, r21)
			r21 = (0.0 - r3)
			r29 = fma(r17, r21, r17)
			r17 = fma(r25, (-2.0), r35)
			r25 = fma(r5, (-2.0), r12)
			r5 = (r8 + (-0.5))
			r8 = fma(r32, 0, r28)
			r28 = fma(r4, r16, r36)
			r16 = fma(r24, r29, r6)
			r24 = fma(r26, r29, r10)
			r10 = (r13 + (-0.5))
			r13 = fma(r5, 0, r33)
			r5 = fma(r25, r1, r8)
			r25 = fma(r7, (-2.0), r11)
			r11 = A.ScaleAttr[3]
			r7 = fma(r27, r29, r28)
			r28 = A.ScaleAttr[4]
			r29 = fma(r3, 3, r16)
			r16 = fma(r3, 3, r24)
			r24 = fma(r10, 0, r17)
			r17 = (r1 + D[2][4])
			r10 = fma(r19, r1, r13)
			r13 = fma(r3, 3, r7)
			r3 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r27 = (r9 * r29)
			r9 = (r16 * r34)
			r34 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r8 = fma(r25, r1, r24)
			r25 = cos(r5)
			r1 = sin(r5)
			r5 = sin(r8)
			r24 = cos(r8)
			K[26] = (r9 * D[3][3])
			r9 = cos(r10)
			r8 = (r13 * r11)
			r11 = sin(r10)
			K[29] = (r27 * D[3][2])
			r27 = (r17 * (-0.043943305035189187))
			r10 = exp2(r27)
			r27 = fma((-32.830826421560914), r10, 32.830826421560914)
			r10 = (0.0 - r27)
			r27 = (r17 + r10)
			r10 = (r27 * 33.33336512250753)
			r27 = (r10 * 0)
			r10 = (r27 * 0)
			r13 = (r27 * (-1))
			r33 = (r27 * 0)
			r27 = (r17 * (-0.043943305035189187))
			r17 = exp2(r27)
			r27 = fma(r17, (-33.33336512250753), 33.33336512250753)
			r17 = fma(r27, r3, r10)
			K[21] = (r8 * D[3][4])
			r8 = (r1 * r11)
			r10 = (r25 * r9)
			K[25] = (r24 * r25)
			K[24] = (r24 * r9)
			K[22] = (0.0 - r5)
			r3 = (r25 * r11)
			r25 = (r1 * r9)
			K[8] = fma(r5, r10, r8)
			K[30] = (r24 * r11)
			K[11] = (r24 * r1)
			r24 = fma(r17, r28, r34)
			r17 = (0.0 - r25)
			K[9] = fma(r5, r3, r17)
			r17 = fma(r27, r7, r13)
			r7 = (0.0 - r3)
			K[15] = fma(r5, r25, r7)
			r25 = fma(r27, r19, r33)
			K[18] = fma(r5, r8, r10)
			r8 = fma(r17, r28, r16)
			r16 = (r24 * D[4][1])
			r17 = fma(r25, r28, r29)
			r28 = (r24 * D[6][1])
			r29 = (r24 * D[5][1])
			r24 = fma(r8, D[4][2], r16)
			r16 = fma(r8, D[6][2], r28)
			r28 = fma(r8, D[5][2], r29)
			r29 = fma(r17, D[4][3], r24)
			r24 = fma(r17, D[5][3], r28)
			K[12] = (r29 + D[4][4])
			r29 = fma(r17, D[6][3], r16)
			K[16] = (r24 + D[5][4])
			K[27] = (r29 + D[6][4])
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-0.10000000149011612), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[29] * r6)
			r6 = (r5 * K[22])
			r9 = (K[21] * r7)
			r7 = (r5 * K[25])
			r10 = fma(r8, K[24], r6)
			r6 = fma(r8, K[8], r7)
			r7 = fma(K[30], r9, r10)
			r10 = (r5 * K[11])
			r11 = fma(K[9], r9, r6)
			r6 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[15], r10)
			r10 = (0.0 + r11)
			r11 = (r6 * K[23])
			r12 = fma(0.0, r8, r7)
			r7 = fma(K[18], r9, r5)
			r5 = fma(r10, K[10], r11)
			r11 = (r6 * K[14])
			r8 = (0.0 + r7)
			r7 = fma(0.0, r9, r12)
			r9 = (r6 * K[19])
			r6 = fma(r10, K[20], r11)
			r11 = fma(r8, K[28], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r10, K[13], r9)
			r10 = fma(r8, K[7], r6)
			r6 = fma(K[12], r5, r11)
			r11 = fma(r8, K[17], r7)
			r7 = fma(K[16], r5, r10)
			r10 = (r6 * W[0][1])
			r8 = (r6 * W[1][1])
			r9 = fma(K[27], r5, r11)
			r11 = (r6 * W[2][1])
			r5 = (r6 * W[9][1])
			r12 = fma(r7, W[0][2], r10)
			r10 = fma(r7, W[1][2], r8)
			r8 = (r6 * W[3][1])
			r13 = fma(r7, W[2][2], r11)
			r11 = fma(r9, W[0][3], r12)
			r12 = fma(r9, W[1][3], r10)
			r10 = fma(r7, W[3][2], r8)
			r8 = fma(r9, W[2][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = fma(r9, W[3][3], r10)
			r10 = (r8 + W[2][4])
			r8 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + W[3][4])
			r12 = (r10 + 0.20000000298023224)
			r10 = fma(r11, W[7][2], r8)
			r8 = fma(r11, W[6][2], r14)
			r14 = (r6 * W[11][1])
			r11 = (r6 * W[8][1])
			r6 = fma(r12, W[7][3], r10)
			r10 = fma(r12, W[6][3], r8)
			r12 = fma(r7, W[11][2], r14)
			r14 = fma(r7, W[9][2], r5)
			r5 = fma(r7, W[8][2], r11)
			r7 = fma(r13, W[7][4], r6)
			r6 = fma(r13, W[6][4], r10)
			r10 = (1.0 / r7)
			r7 = fma(r9, W[11][3], r12)
			r12 = fma(r9, W[9][3], r14)
			r14 = fma(r9, W[8][3], r5)
			r5 = (r7 + W[11][4])
			r7 = (r12 + W[9][4])
			r12 = (r14 + W[8][4])
			r14 = (r6 * r10)
			r10 = (r14 * r5)
			r2 = r12
			r4 = r7
			r1 = r10
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

