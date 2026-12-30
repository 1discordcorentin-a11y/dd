-- oink.industries
-- lua source: lua/zarev/vp/za0225/ew0225_bullet__smoke02.lua
local H = ...
local band = H.band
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = A.ScaleAttr[1]
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r10 = mn(0.0, r4)
			r4 = sqrt(r9)
			K[13] = (r6 > 0.0)
			r6 = (r10 + (-0.0))
			r10 = clamp(r6, 0.0, 1.0)
			r6 = (r5 > 0.0)
			r5 = r8
			r11 = r9
			if K[13] then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = (r10 + r7)
			r7 = r2
			if (not K[13]) then
				r7 = 0
			end
			K[9] = r7
			if r6 then
				r2 = rsq(r8)
				r5 = r2
			end
			r2 = (r4 > 0.0)
			if K[13] then
				K[20] = (r7 * D[8][1])
			end
			if K[13] then
				r4 = (r7 * D[9][1])
				r8 = r4
			else
				r8 = 0
			end
			if K[13] then
				r4 = (r7 * D[10][1])
				K[9] = r4
			end
			if r2 then
				r4 = rsq(r9)
				r11 = r4
			end
			r4 = r11
			if r6 then
				r11 = (r5 * D[8][2])
				r9 = r11
			else
				r9 = 0
			end
			r11 = r9
			if r6 then
				r9 = (r5 * D[9][2])
				r7 = r9
			else
				r7 = 0
			end
			r9 = r7
			if r6 then
				r7 = (r5 * D[10][2])
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if (not r6) then
				r7 = 0
			end
			if (not r6) then
				r9 = 0
			end
			if (not r6) then
				r11 = 0
			end
			if (not r2) then
				r4 = 0
			end
			r6 = r4
			if r2 then
				r5 = (r4 * D[8][3])
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r2 then
				r10 = (r4 * D[9][3])
				r13 = r10
			else
				r13 = 0
			end
			if r2 then
				r10 = (r4 * D[10][3])
				r6 = r10
			end
			if (not r2) then
				r5 = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = (r3 >= 0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r4 = (r3 >= 0.10999999940395355)
			r14 = (r4 and 1.0 or 0.0)
			r4 = fma(r10, 0, 0)
			r15 = (r3 + (-0.10999999940395355))
			r16 = fma(r10, 0, 0)
			r17 = fma(2.8181818551268458, r2, 0)
			r18 = (0.0 - r14)
			r19 = fma(r10, r18, r10)
			r10 = fma(2.8181818551268458, r2, 0)
			r2 = (r3 >= 0.2199999988079071)
			r18 = (r2 and 1.0 or 0.0)
			r2 = fma(0, r15, 0.31000000238418579)
			r20 = (r3 + (-0.2199999988079071))
			r21 = fma(r17, r19, r4)
			r4 = fma(0, r15, 0.31000000238418579)
			r15 = (0.0 - r18)
			r17 = fma(r14, r15, r14)
			r15 = fma(r10, r19, r16)
			r16 = (r3 + (-0.31000000238418579))
			r10 = fma(15.333333333333334, r20, 0.31000000238418579)
			r19 = (r3 >= 0.31000000238418579)
			r14 = (r19 and 1.0 or 0.0)
			r19 = fma(r2, r17, r21)
			r2 = fma(r4, r17, r15)
			r4 = A.ScaleAttr[2]
			r17 = fma(3.7058819095155844, r16, 1.690000057220459)
			r15 = fma(3.7058819095155844, r16, 1.690000057220459)
			r16 = (r3 + (-0.47999998927116394))
			r21 = fma(15.333333333333334, r20, 0.31000000238418579)
			r20 = (0.0 - r14)
			r22 = fma(r18, r20, r18)
			K[10] = A.ScaleAttr[4]
			r20 = (r3 >= 0.47999998927116394)
			r18 = (r20 and 1.0 or 0.0)
			r20 = fma(2.5555552428151995, r16, 2.3199999332427979)
			r23 = fma(2.5555552428151995, r16, 2.3199999332427979)
			r16 = fma(r10, r22, r19)
			r10 = fma(r21, r22, r2)
			K[19] = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			r22 = (0.0 - r18)
			r19 = fma(r14, r22, r14)
			K[7] = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r24 = (r3 + (-0.6600000262260437))
			r25 = (r3 >= 0.6600000262260437)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r1 + D[2][4])
			r1 = (r3 >= 0.75999999046325684)
			r27 = (r1 and 1.0 or 0.0)
			r1 = fma(r17, r19, r16)
			r16 = fma(2.7000007748606594, r24, 2.7799999713897705)
			r17 = fma(2.7000007748606594, r24, 2.7799999713897705)
			r24 = (0.0 - r26)
			r28 = fma(r18, r24, r18)
			r24 = (r3 + (-0.75999999046325684))
			r18 = fma(r15, r19, r10)
			r15 = (r3 >= 0.99000000953674316)
			r3 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r27)
			r19 = fma(r26, r15, r26)
			r26 = fma(r20, r28, r1)
			r20 = fma(r24, 0.43478319460137455, 3.0499999523162842)
			r1 = fma(r24, 0.43478319460137455, 3.0499999523162842)
			r24 = fma(r23, r28, r18)
			r23 = (0.0 - r3)
			r28 = fma(r27, r23, r27)
			r27 = fma(r16, r19, r26)
			r16 = (r25 * (-1/0))
			r26 = exp2(r16)
			r16 = fma((-0), r26, 0)
			r26 = (0.0 - r16)
			r16 = (r25 + r26)
			r26 = (r16 * 1)
			r16 = (r26 * 1.0000000656873453e-05)
			K[17] = (r16 * 0)
			r26 = (r16 * 1)
			K[11] = (r16 * 0)
			K[8] = (r26 * r8)
			r8 = fma(r17, r19, r24)
			r17 = fma(r20, r28, r27)
			r20 = (r26 * r9)
			r9 = (r26 * r13)
			r13 = fma(r1, r28, r8)
			r1 = fma(r3, 3.1500000953674316, r17)
			r17 = fma(K[17], r11, r20)
			r11 = fma(K[17], r5, r9)
			r9 = fma(r3, 3.1500000953674316, r13)
			r13 = (r12 * r1)
			r12 = (r25 * (-1/0))
			r25 = exp2(r12)
			K[18] = fma(r25, (-1), 1)
			r25 = fma(K[11], r7, r17)
			r7 = (r9 * r4)
			K[12] = (r13 * D[3][2])
			r13 = fma(K[11], r6, r11)
			r6 = fma(K[18], r22, r25)
			K[21] = (r7 * D[3][3])
			r7 = fma(K[18], r14, r13)
			K[15] = fma(r6, K[10], r21)
			K[16] = fma(r7, K[10], r2)
			K[14] = (0.0 - W[19][3])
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
			r5 = i2f(vid)
			r6 = r5
			r7 = band(f2i(r5), 1)
			r8 = (r7 ~= 0)
			r7 = band(f2i(r5), 2)
			r5 = (r7 ~= 0)
			if K[13] then
				r6 = K[20]
			end
			r7 = r6
			if (not K[13]) then
				r7 = 0
			end
			if r8 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r10 = r6
			if (not r8) then
				r9 = (-0.5)
			end
			if (not r5) then
				r10 = (-0.5)
			end
			r5 = fma(K[17], r7, K[8])
			r7 = fma(K[11], K[9], r5)
			r5 = fma(K[18], K[7], r7)
			r7 = fma(0.5, 0, r9)
			r9 = fma(r5, K[10], K[19])
			r5 = fma(0.5, 0, r10)
			r10 = (K[12] * r7)
			r7 = (r9 * D[4][1])
			r8 = (r9 * D[5][1])
			r6 = (K[21] * r5)
			r5 = (r10 * W[12][1])
			r11 = (r10 * W[13][1])
			r12 = fma(K[15], D[4][2], r7)
			r7 = (r9 * D[6][1])
			r9 = (r10 * W[14][1])
			r10 = fma(r6, W[12][2], r5)
			r5 = fma(K[15], D[5][2], r8)
			r8 = fma(r6, W[13][2], r11)
			r11 = fma(K[16], D[4][3], r12)
			r12 = fma(K[15], D[6][2], r7)
			r7 = fma(r6, W[14][2], r9)
			r6 = fma(0.0, W[12][3], r10)
			r10 = fma(K[16], D[5][3], r5)
			r5 = fma(0.0, W[13][3], r8)
			r8 = (r11 + D[4][4])
			r11 = fma(K[16], D[6][3], r12)
			r12 = fma(0.0, W[14][3], r7)
			r7 = (r6 + W[12][4])
			r6 = (r10 + D[5][4])
			r10 = (r5 + W[13][4])
			r5 = (r11 + D[6][4])
			r11 = (r12 + W[14][4])
			r12 = (r7 + r8)
			r7 = (r10 + r6)
			r6 = (r11 + r5)
			r11 = (r12 * W[0][1])
			r5 = (r12 * W[1][1])
			r10 = (r12 * W[2][1])
			r8 = (r12 * W[11][1])
			r9 = (r12 * W[9][1])
			r13 = (r12 * W[8][1])
			r14 = fma(r7, W[0][2], r11)
			r11 = fma(r7, W[1][2], r5)
			r5 = fma(r7, W[2][2], r10)
			r10 = (r12 * W[3][1])
			r12 = fma(r7, W[11][2], r8)
			r8 = fma(r7, W[9][2], r9)
			r9 = fma(r6, W[0][3], r14)
			r14 = fma(r6, W[1][3], r11)
			r11 = fma(r6, W[2][3], r5)
			r5 = fma(r7, W[3][2], r10)
			r10 = fma(r6, W[11][3], r12)
			r12 = fma(r6, W[9][3], r8)
			r8 = (r9 + W[0][4])
			r9 = (r14 + W[1][4])
			r14 = (r11 + W[2][4])
			r11 = fma(r6, W[3][3], r5)
			r5 = (r12 + W[9][4])
			r12 = (r8 * W[7][1])
			r15 = (r8 * W[6][1])
			r8 = fma(K[12], 0.30000001192092896, r14)
			r14 = (r11 + W[3][4])
			r11 = fma(r9, W[7][2], r12)
			r12 = fma(r9, W[6][2], r15)
			r9 = fma(r8, W[7][3], r11)
			r11 = fma(r8, W[6][3], r12)
			r12 = fma(r7, W[8][2], r13)
			r13 = fma(r14, W[7][4], r9)
			r9 = fma(r14, W[6][4], r11)
			r14 = (1.0 / r13)
			r13 = fma(r6, W[8][3], r12)
			r12 = (r10 + W[11][4])
			r10 = (r13 + W[8][4])
			r3 = r10
			r2 = r5
			r5 = (r9 * r14)
			r14 = fma(r12, r5, K[14])
			r1 = r14
			r4 = r12
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

