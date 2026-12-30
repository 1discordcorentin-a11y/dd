-- oink.industries
-- lua source: lua/zarev/vp/za0605/ew0605_bullet__emit_line_near.lua
local H = ...
local band = H.band
local clamp = H.clamp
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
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
			r1 = A.ScaleAttr[1]
			r4 = mn(0.0, r2)
			r2 = (r4 + (-0.0))
			r4 = clamp(r2, 0.0, 1.0)
			r2 = (r4 + r1)
			r4 = (1.0 / r3)
			r3 = (K[5] * r4)
			K[16] = A.LocalVecAttr[1]
			K[13] = A.LocalVecAttr[2]
			K[41] = A.LocalVecAttr[3]
			r4 = (K[5] + D[2][4])
			K[29] = A.EmtMat2Attr[1]
			K[25] = A.EmtMat2Attr[2]
			K[22] = A.EmtMat2Attr[3]
			r1 = (K[5] < 0.0010000000474974513)
			K[15] = A.EmtMat0Attr[1]
			K[11] = A.EmtMat0Attr[2]
			K[40] = A.EmtMat0Attr[3]
			K[8] = A.EmtMat1Attr[1]
			K[31] = A.EmtMat1Attr[2]
			K[34] = A.EmtMat1Attr[3]
			r5 = (r4 * r4)
			r6 = (K[5] * K[5])
			r7 = (r5 * 0)
			r5 = (r6 * 0)
			r6 = (r7 * 0.5)
			r8 = (r6 * 0)
			r6 = (r7 * 0.5)
			r9 = (r6 * (-1))
			r6 = (r7 * 0.5)
			r7 = (r6 * 0)
			r6 = fma(r4, K[16], r8)
			r8 = fma(r4, K[13], r9)
			r9 = fma(r4, K[41], r7)
			r7 = (r5 * 0.5)
			r4 = (r7 * (-1))
			r7 = (r5 * 0.5)
			r10 = (r7 * 0)
			r7 = (r5 * 0.5)
			r5 = (r7 * 0)
			r7 = fma(K[5], K[13], r4)
			r4 = fma(K[5], K[16], r5)
			r5 = fma(K[5], K[41], r10)
			K[38] = r4
			K[37] = r7
			K[28] = r5
			if r1 then
				r1 = (K[16] * K[16])
				r5 = fma(K[13], K[13], r1)
				r1 = fma(K[41], K[41], r5)
				r5 = rsq(r1)
				r1 = (r5 * K[13])
				r7 = (r5 * K[16])
				r4 = (r5 * K[41])
				r5 = fma(r1, (-0.0010000000474974513), r8)
				r1 = fma(r7, (-0.0010000000474974513), r6)
				r7 = fma(r4, (-0.0010000000474974513), r9)
				K[38] = r1
				K[37] = r5
				K[28] = r7
			end
			r7 = (0.0 - K[38])
			r5 = (r6 + r7)
			r7 = (0.0 - K[37])
			r1 = (r8 + r7)
			r7 = (0.0 - K[28])
			r4 = (r9 + r7)
			r7 = (r5 * K[15])
			r10 = (r5 * K[8])
			r11 = (r3 + 0)
			r12 = fma(r1, K[11], r7)
			r7 = (r5 * K[29])
			r5 = fma(r1, K[31], r10)
			r10 = fma(r4, K[40], r12)
			r12 = fma(r1, K[25], r7)
			r7 = fma(r4, K[34], r5)
			r5 = (0.0 + r10)
			r10 = fma(r4, K[22], r12)
			r4 = (0.0 + r7)
			r7 = (r5 * r5)
			r12 = (0.0 + r10)
			r10 = fma(r4, r4, r7)
			r7 = fma(r12, r12, r10)
			r10 = sqrt(r7)
			r7 = (r3 >= 0)
			r1 = (r7 and 1.0 or 0.0)
			r7 = (r10 < 0.0010000000474974513)
			K[14] = r5
			K[35] = r4
			K[23] = r12
			if r7 then
				r7 = (r6 * K[29])
				r12 = (r6 * K[8])
				r4 = (r6 * K[15])
				r5 = fma(r8, K[25], r7)
				r7 = fma(r8, K[31], r12)
				r12 = fma(r8, K[11], r4)
				r4 = fma(r9, K[22], r5)
				r5 = fma(r9, K[34], r7)
				r7 = fma(r9, K[40], r12)
				r12 = (0.0 + r4)
				r4 = (0.0 + r5)
				r5 = (0.0 + r7)
				K[14] = r5
				K[35] = r4
				K[23] = r12
			end
			r12 = (K[14] * K[14])
			r4 = A.ScaleAttr[2]
			r5 = fma(r11, 3.0499998770654217, 0.34000000357627869)
			r7 = (r3 >= 0.20000000298023224)
			r10 = (r7 and 1.0 or 0.0)
			r7 = fma(K[35], K[35], r12)
			r12 = fma(r1, (-0.34000000357627869), 0.34000000357627869)
			r13 = fma(r1, (-0.34000000357627869), 0.34000000357627869)
			r14 = (0.0 - r10)
			r15 = fma(r1, r14, r1)
			r1 = fma(K[23], K[23], r7)
			r7 = rsq(r1)
			r1 = (r3 >= 0.80000001192092896)
			r14 = (r1 and 1.0 or 0.0)
			r1 = (r3 + (-0.20000000298023224))
			r16 = fma(r5, r15, r13)
			r5 = fma(r11, 3.0499998770654217, 0.34000000357627869)
			r11 = (0.0 - r14)
			r13 = fma(r10, r11, r10)
			r10 = fma((-0.26666660706202278), r1, 0.94999998807907104)
			r11 = (r3 + (-0.80000001192092896))
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			K[19] = (r7 * K[35])
			r17 = fma(r10, r13, r16)
			r10 = fma((-0.26666660706202278), r1, 0.94999998807907104)
			K[18] = (r7 * K[23])
			r1 = (0.0 - r3)
			r16 = fma(r14, r1, r14)
			r1 = fma((-3.7000003241002752), r11, 0.79000002145767212)
			r14 = (0.0 - W[16][3])
			r18 = (K[19] * r14)
			r14 = fma(r5, r15, r12)
			r15 = fma((-3.7000003241002752), r11, 0.79000002145767212)
			K[36] = (r7 * K[14])
			r7 = (0.0 - W[16][1])
			r11 = (K[18] * r7)
			r7 = fma(r1, r16, r17)
			r17 = (0.0 - W[16][2])
			r1 = (0.0 - r18)
			r18 = fma(K[18], r17, r1)
			r1 = fma(r10, r13, r14)
			r14 = (0.0 - W[16][2])
			r10 = (K[36] * r14)
			r14 = (0.0 - W[16][3])
			r13 = (0.0 - r11)
			r11 = fma(K[36], r14, r13)
			r13 = fma(r3, 0.05000000074505806, r7)
			r7 = (r18 * r18)
			r14 = fma(r15, r16, r1)
			r15 = (0.0 - W[16][1])
			r1 = (0.0 - r10)
			r10 = fma(K[19], r15, r1)
			r1 = (r13 * r4)
			r4 = fma(r11, r11, r7)
			r7 = fma(r3, 0.05000000074505806, r14)
			K[30] = (r1 * D[3][3])
			r1 = fma(r10, r10, r4)
			r4 = (r2 * r7)
			r2 = rsq(r1)
			r1 = A.ScaleAttr[4]
			K[39] = (r4 * D[3][2])
			r4 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			K[10] = (r18 * r2)
			K[9] = (r11 * r2)
			K[12] = (r10 * r2)
			r10 = fma(r6, r1, r4)
			r6 = fma(r8, r1, r7)
			r8 = fma(r9, r1, r14)
			r9 = (r10 * K[29])
			r14 = (r10 * K[15])
			K[17] = (r10 * K[8])
			r10 = fma(r6, K[11], r14)
			r14 = fma(r6, K[31], K[17])
			r1 = fma(r6, K[25], r9)
			r6 = fma(r8, K[40], r10)
			r10 = fma(r8, K[34], r14)
			r14 = fma(r8, K[22], r1)
			K[20] = (r6 + D[4][4])
			K[21] = (r10 + D[5][4])
			K[32] = (r14 + D[6][4])
			K[24] = (0.0 - K[20])
			r14 = (0.0 - W[17][2])
			r10 = (K[21] + r14)
			r14 = (0.0 - W[17][3])
			r6 = (K[32] + r14)
			K[26] = (0.0 - K[32])
			r14 = (0.0 - W[17][1])
			r1 = (K[20] + r14)
			r14 = (r1 * r1)
			r1 = fma(r10, r10, r14)
			K[27] = (0.0 - K[21])
			r10 = fma(r6, r6, r1)
			r6 = sqrt(r10)
			r10 = mn(r6, 8)
			K[33] = (r10 * 0.125)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r4 = 0
			r3 = 1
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
			r5 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[30] * r5)
			r5 = (K[36] * r8)
			r7 = (K[19] * r8)
			r6 = (K[18] * r8)
			r8 = (K[39] * r9)
			r9 = fma(K[10], r8, r5)
			r5 = fma(K[9], r8, r7)
			r10 = fma(K[12], r8, r6)
			r6 = (0.0 + r9)
			r9 = (0.0 + r5)
			r5 = (r6 * r6)
			r8 = (0.0 + r10)
			r10 = fma(r9, r9, r5)
			r5 = fma(r8, r8, r10)
			r10 = sqrt(r5)
			r11 = (r10 > 0.0)
			r10 = (r6 + K[20])
			r12 = (r9 + K[21])
			r13 = (r8 + K[32])
			r14 = r7
			r7 = K[17]
			r15 = K[14]
			r16 = K[35]
			r17 = K[23]
			r18 = r10
			r19 = r13
			r20 = r12
			if r11 then
				r11 = (0.0 < D[2][4])
				r21 = K[14]
				r22 = K[35]
				if r11 then
					r14 = D[2][4]
				end
				r23 = r14
				if r11 then
					r24 = (1.0 / r14)
					r23 = r24
				end
				if r11 then
					r24 = (r23 * K[35])
					r7 = r24
				end
				r24 = r7
				if r11 then
					r7 = (r23 * K[14])
					r15 = r7
				end
				r7 = r15
				if r11 then
					r15 = (r23 * K[23])
					r16 = r15
				end
				r15 = r16
				if (not r11) then
					r11 = (K[5] + 1.0)
					r16 = (r11 * r11)
					r23 = (r16 * 0)
					r16 = (r23 * 0.5)
					r14 = (r16 * (-1))
					r16 = (r23 * 0.5)
					r25 = (r16 * 0)
					r16 = (r23 * 0.5)
					r23 = (r16 * 0)
					r16 = fma(r11, K[16], r23)
					r23 = fma(r11, K[13], r14)
					r14 = fma(r11, K[41], r25)
					r25 = (0.0 - K[38])
					r11 = (r16 + r25)
					r25 = (0.0 - K[37])
					r16 = (r23 + r25)
					r25 = (0.0 - K[28])
					r23 = (r14 + r25)
					r25 = (r11 * K[29])
					r14 = (r11 * K[15])
					r26 = (r11 * K[8])
					r11 = fma(r16, K[25], r25)
					r25 = fma(r16, K[11], r14)
					r14 = fma(r16, K[31], r26)
					r26 = fma(r23, K[22], r11)
					r11 = fma(r23, K[40], r25)
					r25 = fma(r23, K[34], r14)
					r23 = (0.0 + r26)
					r26 = (0.0 + r11)
					r11 = (0.0 + r25)
					r21 = r26
					r22 = r11
					r17 = r23
					r15 = r23
					r7 = r26
					r24 = r11
				end
				r11 = (r21 * r21)
				r26 = rsq(r5)
				r5 = fma(r22, r22, r11)
				r11 = fma(r17, r17, r5)
				r5 = (r6 * r26)
				r6 = sqrt(r11)
				r23 = (r9 * r26)
				r9 = (r8 * r26)
				r8 = (r6 > 0.0)
				if r8 then
					r8 = (r15 * 4)
					r15 = rsq(r11)
					r11 = (r15 * r21)
					r21 = (r15 * r22)
					r22 = (r15 * r17)
					r15 = (r5 * r11)
					r11 = fma(r23, r21, r15)
					r21 = (r7 * 4)
					r7 = fma(r9, r22, r11)
					r11 = (r24 * 4)
					r24 = fma(r7, r21, r10)
					r10 = fma(r7, r11, r12)
					r12 = fma(r7, r8, r13)
					r18 = r24
					r19 = r12
					r20 = r10
				end
			end
			r10 = (K[24] + r18)
			r18 = (K[26] + r19)
			r19 = (K[27] + r20)
			r20 = fma(K[33], r10, K[20])
			r10 = fma(K[33], r19, K[21])
			r19 = fma(K[33], r18, K[32])
			r18 = (r20 * W[11][1])
			r12 = (r20 * W[10][1])
			r24 = (r20 * W[9][1])
			r7 = (r20 * W[8][1])
			r20 = fma(r10, W[11][2], r18)
			r18 = fma(r10, W[10][2], r12)
			r12 = fma(r10, W[9][2], r24)
			r24 = fma(r10, W[8][2], r7)
			r10 = fma(r19, W[11][3], r20)
			r20 = fma(r19, W[10][3], r18)
			r18 = fma(r19, W[9][3], r12)
			r12 = fma(r19, W[8][3], r24)
			r19 = (r10 + W[11][4])
			r10 = (r20 + W[10][4])
			r20 = (r18 + W[9][4])
			r18 = (r12 + W[8][4])
			r2 = r18
			r4 = r20
			r1 = r10
			r3 = r19
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

