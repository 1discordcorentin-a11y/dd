-- oink.industries
-- lua source: lua/zarev/vp/za0443/ew0443_1_bullet__shock_core.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
		K[5] = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r1 = trunc(r3)
		r3 = toint(r1)
		K[6] = (K[5] >= r3)
		K[7] = (not K[6])
		if K[6] then
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[6] then
			r2 = (r1 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[7]) then
		else
			r2 = A.RandomAttr[1]
			r1 = (D[8][1] * D[8][1])
			r4 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r1)
			r1 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[10][2], D[10][2], r1)
			r1 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r1)
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r4)
			r4 = A.ScaleAttr[1]
			K[28] = (r5 > 0.0)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = mn(0.0, r2)
			r2 = r7
			r11 = r5
			r5 = r8
			if K[28] then
				r12 = rsq(r1)
				r1 = r12
			else
				r1 = 0
			end
			r12 = r1
			if (not K[28]) then
				r12 = 0
			end
			K[16] = r12
			if r10 then
				r1 = rsq(r7)
				r2 = r1
			end
			r1 = (r9 > 0.0)
			r9 = (r6 + (-0.0))
			r6 = clamp(r9, 0.0, 1.0)
			if (not K[28]) then
				r11 = 0
			end
			K[18] = r11
			if r1 then
				r11 = rsq(r8)
				r5 = r11
			end
			if K[28] then
				r11 = (r12 * D[8][1])
				K[18] = r11
			end
			if K[28] then
				K[35] = (r12 * D[9][1])
			end
			r11 = (r6 + r4)
			if K[28] then
				r6 = (r12 * D[10][1])
				K[16] = r6
			end
			if r10 then
				r6 = (r2 * D[8][2])
				r12 = r6
			else
				r12 = 0
			end
			K[26] = r12
			if r10 then
				r12 = (r2 * D[9][2])
				K[37] = r12
			else
				K[37] = 0
			end
			if r10 then
				r12 = (r2 * D[10][2])
				K[45] = r12
			else
				K[45] = 0
			end
			if (not r10) then
				K[26] = 0
			end
			if r1 then
				r10 = (r5 * D[8][3])
				r12 = r10
			else
				r12 = 0
			end
			K[29] = r12
			if r1 then
				r12 = (r5 * D[9][3])
				r10 = r12
			else
				r10 = 0
			end
			K[24] = r10
			if r1 then
				r10 = (r5 * D[10][3])
				r5 = r10
			else
				r5 = 0
			end
			K[34] = r5
			if (not r1) then
				K[34] = 0
			end
			if (not r1) then
				K[24] = 0
			end
			if (not r1) then
				K[29] = 0
			end
			r1 = (1.0 / r3)
			r3 = (K[5] * r1)
			K[41] = A.LocalVecAttr[1]
			K[33] = A.LocalVecAttr[2]
			K[19] = A.LocalVecAttr[3]
			r1 = (K[5] + D[2][4])
			K[42] = (K[5] < 0.0010000000474974513)
			r5 = (r1 * (-0.1202942075464391))
			r10 = exp2(r5)
			r5 = fma((-11.993054773173956), r10, 11.993054773173956)
			r10 = (0.0 - r5)
			r5 = (r1 + r10)
			r10 = (r5 * 12.500002607703752)
			r5 = (r10 * 0)
			K[12] = (r5 * 0)
			K[10] = (r5 * (-1))
			K[8] = (r5 * 0)
			r5 = (K[10] * K[37])
			r10 = (K[10] * K[24])
			r12 = fma(K[12], K[26], r5)
			r5 = fma(K[12], K[29], r10)
			r10 = (r1 * (-0.1202942075464391))
			r1 = exp2(r10)
			K[9] = fma(r1, (-12.500002607703752), 12.500002607703752)
			r1 = (K[5] * (-0.1202942075464391))
			r10 = exp2(r1)
			r1 = fma((-11.993054773173956), r10, 11.993054773173956)
			r10 = (0.0 - r1)
			r1 = (K[5] + r10)
			r10 = (r1 * 12.500002607703752)
			r1 = (r10 * 0)
			K[48] = (r1 * 0)
			K[46] = (r1 * (-1))
			K[39] = (r1 * 0)
			r1 = (K[46] * K[37])
			r10 = (K[46] * K[24])
			r2 = fma(K[8], K[45], r12)
			r12 = fma(K[8], K[34], r5)
			r5 = fma(K[48], K[26], r1)
			r1 = fma(K[48], K[29], r10)
			K[23] = fma(K[9], K[33], r2)
			K[25] = fma(K[9], K[19], r12)
			r12 = fma(K[39], K[45], r5)
			r5 = fma(K[39], K[34], r1)
			r1 = (K[5] * (-0.1202942075464391))
			r2 = exp2(r1)
			K[27] = fma(r2, (-12.500002607703752), 12.500002607703752)
			r2 = fma(K[27], K[33], r12)
			r12 = fma(K[27], K[19], r5)
			K[30] = r2
			K[32] = r12
			if K[42] then
				r12 = (K[41] * K[41])
				r2 = fma(K[33], K[33], r12)
				r12 = fma(K[19], K[19], r2)
				r2 = rsq(r12)
				r12 = (r2 * K[33])
				K[44] = (r2 * K[41])
				r5 = (r2 * K[19])
				r2 = fma(r12, (-0.0010000000474974513), K[23])
				r12 = fma(r5, (-0.0010000000474974513), K[25])
				K[30] = r2
				K[32] = r12
			end
			r12 = (0.0 - K[30])
			K[38] = (K[23] + r12)
			r12 = (0.0 - K[32])
			K[40] = (K[25] + r12)
			r12 = (r3 >= 0)
			r2 = (r12 and 1.0 or 0.0)
			r12 = (r3 >= 0.12999999523162842)
			r5 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r1 = fma(r2, (-0.27272999286651611), 0.27272999286651611)
			r10 = fma(r2, (-0.27272999286651611), 0.27272999286651611)
			r6 = (0.0 - r5)
			r4 = fma(r2, r6, r2)
			r6 = fma(8.8111541385340377, r12, 0.27272999286651611)
			r2 = fma(r6, r4, r1)
			r6 = (r3 >= 0.28999999165534973)
			r1 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.12999999523162842))
			r8 = (r3 + (-0.28999999165534973))
			r9 = (0.0 - r1)
			r7 = fma(r5, r9, r5)
			r9 = fma(5.6250007217750122, r6, 1.418179988861084)
			r5 = (r3 >= 0.54000002145767212)
			r13 = (r5 and 1.0 or 0.0)
			r5 = fma(8.8111541385340377, r12, 0.27272999286651611)
			r12 = (r3 + (-0.54000002145767212))
			r14 = fma(r9, r7, r2)
			r2 = (0.0 - r13)
			r9 = fma(r1, r2, r1)
			r1 = A.ScaleAttr[2]
			r2 = fma(1.8072793713475024, r8, 2.3181800842285156)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = fma(r5, r4, r10)
			r10 = fma(5.6250007217750122, r6, 1.418179988861084)
			r6 = fma(0.50000006478766035, r12, 2.7699999809265137)
			r4 = fma(r2, r9, r14)
			r2 = (0.0 - r3)
			r14 = fma(r13, r2, r13)
			r2 = fma(1.8072793713475024, r8, 2.3181800842285156)
			r8 = fma(r10, r7, r15)
			K[43] = (0.0 - W[16][3])
			r7 = fma(r6, r14, r4)
			r6 = fma(0.50000006478766035, r12, 2.7699999809265137)
			K[11] = (0.0 - W[16][1])
			r12 = fma(r2, r9, r8)
			K[14] = A.ScaleAttr[4]
			K[13] = (0.0 - W[16][2])
			K[17] = (0.0 - W[16][2])
			r2 = fma(r3, 3, r7)
			K[15] = (0.0 - W[16][3])
			r7 = fma(r6, r14, r12)
			K[20] = (0.0 - W[16][1])
			r14 = (r2 * r1)
			r1 = fma(r3, 3, r7)
			K[21] = (r14 * D[3][3])
			r14 = (r11 * r1)
			K[47] = (r14 * D[3][2])
			K[22] = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			K[31] = fma(K[23], K[14], r14)
			K[36] = fma(K[25], K[14], r11)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r4 = 1
			r2 = 0
			r3 = 0
		else
			r5 = i2f(vid)
			r6 = r5
			r7 = band(f2i(r5), 1)
			r8 = (r7 ~= 0)
			r7 = band(f2i(r5), 2)
			r5 = (r7 ~= 0)
			if (not K[28]) then
				r6 = 0
			end
			r7 = r6
			if K[28] then
				r7 = K[35]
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
			r5 = (K[10] * r7)
			r8 = fma(K[12], K[18], r5)
			r5 = (K[46] * r7)
			r6 = fma(K[8], K[16], r8)
			r8 = fma(K[48], K[18], r5)
			r5 = fma(K[9], K[41], r6)
			r6 = fma(K[39], K[16], r8)
			r8 = fma(K[27], K[41], r6)
			r6 = r8
			if K[42] then
				r8 = fma(K[44], (-0.0010000000474974513), r5)
				r6 = r8
			end
			r8 = (0.0 - r6)
			r11 = (r5 + r8)
			r8 = (r11 * D[4][1])
			r12 = (r11 * D[5][1])
			r13 = (r11 * D[6][1])
			r11 = fma(K[38], D[4][2], r8)
			r8 = fma(K[38], D[5][2], r12)
			r12 = fma(K[38], D[6][2], r13)
			r13 = fma(K[40], D[4][3], r11)
			r11 = fma(K[40], D[5][3], r8)
			r8 = fma(K[40], D[6][3], r12)
			r12 = (0.0 + r13)
			r13 = (0.0 + r11)
			r11 = (0.0 + r8)
			r8 = (r12 * r12)
			r14 = fma(r13, r13, r8)
			r8 = fma(r11, r11, r14)
			r14 = sqrt(r8)
			r8 = (r14 < 0.0010000000474974513)
			r14 = r12
			r12 = r13
			r13 = r11
			if r8 then
				r8 = (r5 * D[6][1])
				r11 = (r5 * D[5][1])
				r15 = (r5 * D[4][1])
				r16 = fma(K[23], D[6][2], r8)
				r8 = fma(K[23], D[5][2], r11)
				r11 = fma(K[23], D[4][2], r15)
				r15 = fma(K[25], D[6][3], r16)
				r16 = fma(K[25], D[5][3], r8)
				r8 = fma(K[25], D[4][3], r11)
				r11 = (0.0 + r15)
				r15 = (0.0 + r16)
				r16 = (0.0 + r8)
				r14 = r16
				r12 = r15
				r13 = r11
			end
			r11 = (r14 * r14)
			r15 = fma(r12, r12, r11)
			r11 = fma(r13, r13, r15)
			r15 = rsq(r11)
			r11 = (r15 * r12)
			r16 = (r15 * r13)
			r8 = (r11 * K[43])
			r17 = (r15 * r14)
			r15 = (r16 * K[11])
			r18 = (0.0 - r8)
			r8 = fma(r16, K[13], r18)
			r18 = (r17 * K[17])
			r19 = (0.0 - r15)
			r15 = fma(r17, K[15], r19)
			r19 = (r8 * r8)
			r20 = (0.0 - r18)
			r18 = fma(r11, K[20], r20)
			r20 = fma(r15, r15, r19)
			r19 = fma(0.5, 0.5, r10)
			r10 = fma(r18, r18, r20)
			r20 = rsq(r10)
			r10 = (K[21] * r19)
			r19 = fma(0.5, 0, r9)
			r9 = (r17 * r10)
			r17 = (r11 * r10)
			r11 = (K[47] * r19)
			r19 = (r16 * r10)
			r10 = (r8 * r20)
			r16 = (r15 * r20)
			r15 = (r18 * r20)
			r20 = fma(r11, r10, r9)
			r10 = fma(r11, r16, r17)
			r17 = fma(r11, r15, r19)
			r19 = (0.0 + r20)
			r11 = (0.0 + r10)
			r10 = (0.0 + r17)
			r17 = fma(r5, K[14], K[22])
			r5 = (r19 * r19)
			r16 = (r17 * D[6][1])
			r9 = (r17 * D[4][1])
			r18 = (r17 * D[5][1])
			r17 = fma(r11, r11, r5)
			r5 = fma(K[31], D[6][2], r16)
			r16 = fma(K[31], D[4][2], r9)
			r9 = fma(K[31], D[5][2], r18)
			r18 = fma(r10, r10, r17)
			r17 = sqrt(r18)
			r21 = fma(K[36], D[6][3], r5)
			r5 = fma(K[36], D[4][3], r16)
			r16 = fma(K[36], D[5][3], r9)
			r9 = (r21 + D[6][4])
			r21 = (r5 + D[4][4])
			r5 = (r16 + D[5][4])
			r16 = (r17 > 0.0)
			r17 = (r19 + r21)
			r21 = (r11 + r5)
			r5 = (r10 + r9)
			r9 = r20
			r20 = K[31]
			r22 = r15
			r15 = r8
			r8 = r14
			r23 = r12
			r24 = r13
			r25 = r17
			r26 = r21
			r27 = r5
			if r16 then
				r16 = (0.0 < D[2][4])
				if r16 then
					r9 = D[2][4]
				end
				if r16 then
					r28 = (1.0 / r9)
					r20 = r28
				end
				r28 = r20
				if r16 then
					r9 = (r20 * r14)
					r22 = r9
				end
				r9 = r22
				if r16 then
					r22 = (r20 * r12)
					r15 = r22
				end
				r22 = r15
				if r16 then
					r15 = (r20 * r13)
					r28 = r15
				end
				r15 = r28
				if (not r16) then
					r16 = (K[5] + 1.0)
					r28 = ((-0.1202942075464391) * r16)
					r20 = exp2(r28)
					r28 = fma((-11.993054773173956), r20, 11.993054773173956)
					r20 = (0.0 - r28)
					r28 = (r16 + r20)
					r20 = (r28 * 12.500002607703752)
					r28 = (r20 * 0)
					r20 = (r28 * 0)
					r13 = (r28 * (-1))
					r12 = (r28 * 0)
					r28 = (r13 * r7)
					r7 = (r13 * K[37])
					r14 = (r13 * K[24])
					r13 = fma(r20, K[18], r28)
					r28 = fma(r20, K[26], r7)
					r7 = fma(r20, K[29], r14)
					r14 = fma(r12, K[16], r13)
					r13 = ((-0.1202942075464391) * r16)
					r16 = exp2(r13)
					r13 = fma(r16, (-12.500002607703752), 12.500002607703752)
					r16 = fma(r12, K[45], r28)
					r28 = fma(r13, K[41], r14)
					r14 = fma(r12, K[34], r7)
					r7 = fma(r13, K[33], r16)
					r16 = (0.0 - r6)
					r6 = (r28 + r16)
					r28 = fma(r13, K[19], r14)
					r13 = (0.0 - K[30])
					r14 = (r7 + r13)
					r13 = (r6 * D[6][1])
					r7 = (r6 * D[4][1])
					r16 = (r6 * D[5][1])
					r6 = (0.0 - K[32])
					r12 = (r28 + r6)
					r28 = fma(r14, D[6][2], r13)
					r13 = fma(r14, D[4][2], r7)
					r7 = fma(r14, D[5][2], r16)
					r14 = fma(r12, D[6][3], r28)
					r28 = fma(r12, D[4][3], r13)
					r13 = fma(r12, D[5][3], r7)
					r12 = (0.0 + r14)
					r14 = (0.0 + r28)
					r28 = (0.0 + r13)
					r8 = r14
					r23 = r28
					r24 = r12
					r9 = r14
					r15 = r12
					r22 = r28
				end
				r28 = (r8 * r8)
				r12 = rsq(r18)
				r18 = fma(r23, r23, r28)
				r28 = fma(r24, r24, r18)
				r18 = (r19 * r12)
				r19 = sqrt(r28)
				r14 = (r11 * r12)
				r11 = (r10 * r12)
				r10 = (r19 > 0.0)
				if r10 then
					r10 = (r9 * 8)
					r9 = rsq(r28)
					r28 = (r9 * r8)
					r8 = (r9 * r23)
					r23 = (r18 * r28)
					r18 = (r9 * r24)
					r9 = fma(r14, r8, r23)
					r14 = (r15 * 8)
					r15 = fma(r11, r18, r9)
					r9 = (r22 * 8)
					r22 = fma(r15, r10, r17)
					r10 = fma(r15, r9, r21)
					r9 = fma(r15, r14, r5)
					r25 = r22
					r26 = r10
					r27 = r9
				end
			end
			r9 = (r25 * W[0][1])
			r10 = (r25 * W[1][1])
			r22 = (r25 * W[2][1])
			r14 = (r25 * W[9][1])
			r15 = fma(r26, W[0][2], r9)
			r9 = fma(r26, W[1][2], r10)
			r10 = fma(r26, W[2][2], r22)
			r22 = (r25 * W[3][1])
			r5 = fma(r26, W[9][2], r14)
			r14 = fma(r27, W[0][3], r15)
			r15 = fma(r27, W[1][3], r9)
			r9 = fma(r27, W[2][3], r10)
			r10 = fma(r26, W[3][2], r22)
			r22 = fma(r27, W[9][3], r5)
			r5 = (r14 + W[0][4])
			r14 = (r15 + W[1][4])
			r15 = (r9 + W[2][4])
			r9 = fma(r27, W[3][3], r10)
			r10 = (r5 * W[7][1])
			r21 = (r5 * W[6][1])
			r5 = (r15 + (-0.20000000298023224))
			r15 = (r9 + W[3][4])
			r9 = fma(r14, W[7][2], r10)
			r10 = fma(r14, W[6][2], r21)
			r21 = (r25 * W[11][1])
			r14 = (r25 * W[8][1])
			r25 = fma(r5, W[7][3], r9)
			r9 = fma(r5, W[6][3], r10)
			r5 = fma(r26, W[11][2], r21)
			r21 = fma(r26, W[8][2], r14)
			r14 = (r22 + W[9][4])
			r22 = fma(r15, W[7][4], r25)
			r25 = fma(r15, W[6][4], r9)
			r15 = (1.0 / r22)
			r22 = fma(r27, W[11][3], r5)
			r5 = fma(r27, W[8][3], r21)
			r21 = (r22 + W[11][4])
			r22 = (r5 + W[8][4])
			r5 = (r25 * r15)
			r15 = (r5 * r21)
			r2 = r22
			r3 = r14
			r1 = r15
			r4 = r21
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

