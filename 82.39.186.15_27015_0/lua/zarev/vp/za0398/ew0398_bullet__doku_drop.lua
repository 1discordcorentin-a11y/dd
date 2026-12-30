-- oink.industries
-- lua source: lua/zarev/vp/za0398/ew0398_bullet__doku_drop.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			K[8] = A.EmtMat0Attr[1]
			K[9] = A.EmtMat0Attr[2]
			K[10] = A.EmtMat0Attr[3]
			K[11] = A.EmtMat1Attr[1]
			K[12] = A.EmtMat1Attr[2]
			K[13] = A.EmtMat1Attr[3]
			K[14] = A.EmtMat2Attr[1]
			K[15] = A.EmtMat2Attr[2]
			K[16] = A.EmtMat2Attr[3]
			r2 = A.ScaleAttr[1]
			r1 = (K[8] * K[8])
			r4 = (K[9] * K[9])
			r5 = (K[10] * K[10])
			r6 = fma(K[11], K[11], r1)
			r1 = fma(K[12], K[12], r4)
			r4 = fma(K[13], K[13], r5)
			r5 = A.RandomAttr[1]
			r7 = fma(K[14], K[14], r6)
			r6 = fma(K[15], K[15], r1)
			K[17] = sqrt(r7)
			r1 = fma(K[16], K[16], r4)
			r4 = sqrt(r6)
			K[18] = sqrt(r1)
			r8 = (K[17] > 0.0)
			r9 = (r4 > 0.0)
			r10 = r4
			r4 = r6
			r11 = r1
			if r8 then
				r12 = rsq(r7)
				r10 = r12
			end
			if r9 then
				r12 = rsq(r6)
				r4 = r12
			end
			r12 = (K[18] > 0.0)
			r6 = mn(0.0, r5)
			if r12 then
				r5 = rsq(r1)
				r11 = r5
			end
			r5 = (r6 + (-0.0))
			r6 = clamp(r5, 0.0, 1.0)
			if r8 then
				r5 = (r10 * K[8])
				K[38] = r5
			else
				K[38] = 0
			end
			r5 = (r6 + r2)
			if r8 then
				r6 = (r10 * K[11])
				K[20] = r6
			else
				K[20] = 0
			end
			if r8 then
				r8 = (r10 * K[14])
				K[19] = r8
			else
				K[19] = 0
			end
			if r9 then
				r8 = (r4 * K[9])
				r10 = r8
			else
				r10 = 0
			end
			K[37] = r10
			if r9 then
				r10 = (r4 * K[12])
				K[28] = r10
			else
				K[28] = 0
			end
			if r9 then
				r10 = (r4 * K[15])
				K[33] = r10
			else
				K[33] = 0
			end
			if r12 then
				r10 = (r11 * K[10])
				r4 = r10
			else
				r4 = 0
			end
			K[46] = r4
			if r12 then
				r4 = (r11 * K[13])
				r10 = r4
			else
				r10 = 0
			end
			K[52] = r10
			if r12 then
				r10 = (r11 * K[16])
				r11 = r10
			else
				r11 = 0
			end
			K[35] = r11
			if (not r9) then
				K[37] = 0
			end
			if (not r12) then
				K[35] = 0
			end
			if (not r12) then
				K[52] = 0
			end
			if (not r12) then
				K[46] = 0
			end
			r12 = (1.0 / r3)
			r3 = (K[5] * r12)
			K[21] = A.LocalVecAttr[1]
			K[22] = A.LocalVecAttr[2]
			K[24] = A.LocalVecAttr[3]
			r12 = (K[5] + D[2][4])
			r9 = (K[5] < 0.0010000000474974513)
			r11 = (r12 * (-0.15200313166341733))
			r10 = exp2(r11)
			r11 = fma((-9.4912190572137671), r10, 9.4912190572137671)
			r10 = (0.0 - r11)
			r11 = (r12 + r10)
			r10 = (r11 * 9.9999976158147774)
			r11 = (r10 * 0.0003499999875202775)
			r10 = (r11 * 0)
			r4 = (r11 * (-1))
			r8 = (r11 * 0)
			r11 = (r4 * K[28])
			r6 = (r4 * K[52])
			r2 = (r4 * K[20])
			r4 = fma(r10, K[37], r11)
			r11 = fma(r10, K[46], r6)
			r6 = fma(r10, K[38], r2)
			r2 = (r12 * (-0.15200313166341733))
			r12 = exp2(r2)
			r2 = fma(r12, (-9.9999976158147774), 9.9999976158147774)
			r12 = (K[5] * (-0.15200313166341733))
			r10 = exp2(r12)
			r12 = fma((-9.4912190572137671), r10, 9.4912190572137671)
			r10 = (0.0 - r12)
			r12 = (K[5] + r10)
			r10 = (r12 * 9.9999976158147774)
			r12 = (r10 * 0.0003499999875202775)
			r10 = (r12 * 0)
			r1 = (r12 * (-1))
			r7 = (r12 * 0)
			r12 = (r1 * K[28])
			r13 = (r1 * K[20])
			r14 = (r1 * K[52])
			r1 = fma(r8, K[19], r6)
			r6 = fma(r8, K[33], r4)
			r4 = fma(r8, K[35], r11)
			r8 = fma(r10, K[37], r12)
			r12 = fma(r10, K[38], r13)
			r13 = fma(r10, K[46], r14)
			r14 = fma(r2, K[21], r1)
			r1 = fma(r2, K[22], r6)
			r6 = fma(r2, K[24], r4)
			r4 = fma(r7, K[33], r8)
			r8 = fma(r7, K[19], r12)
			r12 = fma(r7, K[35], r13)
			r13 = (K[5] * (-0.15200313166341733))
			r7 = exp2(r13)
			r13 = fma(r7, (-9.9999976158147774), 9.9999976158147774)
			r7 = fma(r13, K[21], r8)
			r8 = fma(r13, K[22], r4)
			r4 = fma(r13, K[24], r12)
			K[49] = r7
			K[42] = r8
			K[41] = r4
			if r9 then
				r9 = (K[21] * K[21])
				r4 = fma(K[22], K[22], r9)
				r9 = fma(K[24], K[24], r4)
				r4 = rsq(r9)
				r9 = (r4 * K[22])
				r8 = (r4 * K[21])
				r7 = (r4 * K[24])
				r4 = fma(r9, (-0.0010000000474974513), r1)
				r9 = fma(r8, (-0.0010000000474974513), r14)
				r8 = fma(r7, (-0.0010000000474974513), r6)
				K[49] = r9
				K[42] = r4
				K[41] = r8
			end
			r8 = (0.0 - K[49])
			r4 = (r14 + r8)
			r8 = (0.0 - K[42])
			r9 = (r1 + r8)
			r8 = (0.0 - K[41])
			r7 = (r6 + r8)
			r8 = (r4 * K[8])
			r12 = (r4 * K[11])
			r13 = fma(r9, K[9], r8)
			r8 = (r4 * K[14])
			r4 = fma(r9, K[12], r12)
			r12 = fma(r7, K[10], r13)
			r13 = fma(r9, K[15], r8)
			r8 = fma(r7, K[13], r4)
			r4 = (0.0 + r12)
			r12 = fma(r7, K[16], r13)
			r13 = (0.0 + r8)
			r8 = (r4 * r4)
			r7 = (0.0 + r12)
			r12 = fma(r13, r13, r8)
			r8 = fma(r7, r7, r12)
			r12 = sqrt(r8)
			r8 = (r12 < 0.0010000000474974513)
			K[30] = r4
			K[32] = r13
			K[31] = r7
			if r8 then
				r8 = (r14 * K[14])
				r7 = (r14 * K[11])
				r13 = (r14 * K[8])
				r4 = fma(r1, K[15], r8)
				r8 = fma(r1, K[12], r7)
				r7 = fma(r1, K[9], r13)
				r13 = fma(r6, K[16], r4)
				r4 = fma(r6, K[13], r8)
				r8 = fma(r6, K[10], r7)
				r7 = (0.0 + r13)
				r13 = (0.0 + r4)
				r4 = (0.0 + r8)
				K[30] = r4
				K[32] = r13
				K[31] = r7
			end
			r7 = (K[30] * K[30])
			r13 = (r3 >= 0)
			r4 = (r13 and 1.0 or 0.0)
			r13 = fma(K[32], K[32], r7)
			r7 = fma(K[31], K[31], r13)
			r13 = (r3 >= 0.15000000596046448)
			r8 = (r13 and 1.0 or 0.0)
			r13 = rsq(r7)
			r7 = fma(r4, (-0.31000000238418579), 0.31000000238418579)
			r12 = fma(r4, (-0.31000000238418579), 0.31000000238418579)
			r9 = (0.0 - r8)
			r2 = fma(r4, r9, r4)
			r9 = (r3 + 0)
			r3 = A.ScaleAttr[2]
			K[25] = (r13 * K[32])
			K[40] = (r13 * K[31])
			r4 = fma(r9, 4.5999998013178587, 0.31000000238418579)
			r10 = fma(r9, 4.5999998013178587, 0.31000000238418579)
			K[23] = (r13 * K[30])
			r13 = (0.0 - W[16][3])
			r9 = (K[25] * r13)
			r13 = (0.0 - W[16][1])
			r11 = (K[40] * r13)
			r13 = fma(r4, r2, r7)
			r7 = fma(r10, r2, r12)
			r2 = (0.0 - W[16][2])
			r10 = (K[23] * r2)
			r2 = (0.0 - W[16][2])
			r12 = (0.0 - r9)
			r9 = fma(K[40], r2, r12)
			r2 = (0.0 - W[16][3])
			r12 = (0.0 - r11)
			r11 = fma(K[23], r2, r12)
			r12 = fma(r8, 1, r13)
			r13 = fma(r8, 1, r7)
			r7 = (0.0 - W[16][1])
			r8 = (0.0 - r10)
			r10 = fma(K[25], r7, r8)
			r8 = (r9 * r9)
			r7 = (r12 * r3)
			r12 = (r5 * r13)
			r13 = fma(r11, r11, r8)
			K[34] = (r7 * D[3][3])
			r7 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			K[47] = (r12 * D[3][2])
			r12 = fma(r10, r10, r13)
			r13 = A.ScaleAttr[4]
			r3 = rsq(r12)
			r12 = A.EmtMat0Attr[4]
			K[36] = (r9 * r3)
			K[43] = (r11 * r3)
			K[48] = (r10 * r3)
			r3 = fma(r14, r13, r7)
			r14 = A.EmtMat1Attr[4]
			r7 = fma(r1, r13, r8)
			r8 = A.EmtMat2Attr[4]
			r1 = fma(r6, r13, r5)
			r5 = (r3 * K[8])
			K[45] = (r3 * K[11])
			r6 = (r3 * K[14])
			r3 = fma(r7, K[9], r5)
			r5 = fma(r7, K[12], K[45])
			r13 = fma(r7, K[15], r6)
			r6 = fma(r1, K[10], r3)
			r3 = fma(r1, K[13], r5)
			r5 = fma(r1, K[16], r13)
			K[27] = (r6 + r12)
			K[26] = (r3 + r14)
			K[29] = (r5 + r8)
			r8 = (0.0 - W[17][1])
			r5 = (K[27] + r8)
			r8 = (0.0 - W[17][2])
			r14 = (K[26] + r8)
			K[51] = (0.0 - K[27])
			K[50] = (0.0 - K[29])
			r8 = (r5 * r5)
			r5 = (0.0 - W[17][3])
			r3 = (K[29] + r5)
			r5 = fma(r14, r14, r8)
			r8 = fma(r3, r3, r5)
			r3 = sqrt(r8)
			r8 = mx(r3, 11)
			K[39] = (r8 * 0.090909090909090912)
			K[44] = (0.0 - K[26])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r3 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = K[17]
			r7 = K[18]
			r8 = band(f2i(r5), 1)
			r9 = (r8 ~= 0)
			r8 = band(f2i(r5), 2)
			r5 = (r8 ~= 0)
			if r9 then
				r6 = 0.5
			end
			r8 = r6
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r9) then
				r8 = (-0.5)
			end
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r8)
			r8 = (K[34] * r5)
			r5 = (K[47] * r6)
			r6 = (K[23] * r8)
			r9 = (K[25] * r8)
			r7 = (K[40] * r8)
			r8 = fma(K[36], r5, r6)
			r6 = fma(K[43], r5, r9)
			r9 = fma(K[48], r5, r7)
			r7 = (0.0 + r8)
			r8 = (0.0 + r6)
			r6 = (0.0 + r9)
			r9 = (r7 * r7)
			r5 = fma(r8, r8, r9)
			r9 = fma(r6, r6, r5)
			r5 = sqrt(r9)
			r10 = (r7 + K[27])
			r11 = (r8 + K[26])
			r12 = (r5 > 0.0)
			r13 = (r6 + K[29])
			r14 = K[45]
			r15 = r5
			r5 = K[30]
			r16 = K[32]
			r17 = K[31]
			r18 = r10
			r19 = r13
			r20 = r11
			if r12 then
				r12 = (0.0 < D[2][4])
				r21 = K[30]
				r22 = K[32]
				if r12 then
					r14 = D[2][4]
				end
				if r12 then
					r23 = (1.0 / r14)
					r15 = r23
				end
				r23 = r15
				if r12 then
					r14 = (r15 * K[30])
					r5 = r14
				end
				r14 = r5
				if r12 then
					r5 = (r15 * K[32])
					r16 = r5
				end
				r5 = r16
				if r12 then
					r16 = (r15 * K[31])
					r23 = r16
				end
				r16 = r23
				if (not r12) then
					r12 = (K[5] + 1.0)
					r23 = ((-0.15200313166341733) * r12)
					r15 = exp2(r23)
					r23 = fma((-9.4912190572137671), r15, 9.4912190572137671)
					r15 = (0.0 - r23)
					r23 = (r12 + r15)
					r15 = (r23 * 9.9999976158147774)
					r23 = (r15 * 0.0003499999875202775)
					r15 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = (r24 * K[20])
					r26 = (r24 * K[52])
					r27 = (r24 * K[28])
					r24 = fma(r15, K[38], r23)
					r23 = fma(r15, K[46], r26)
					r26 = fma(r15, K[37], r27)
					r15 = fma(r25, K[19], r24)
					r24 = ((-0.15200313166341733) * r12)
					r12 = exp2(r24)
					r24 = fma(r12, (-9.9999976158147774), 9.9999976158147774)
					r12 = fma(r25, K[33], r26)
					r26 = fma(r24, K[21], r15)
					r15 = fma(r25, K[35], r23)
					r23 = fma(r24, K[22], r12)
					r12 = (0.0 - K[49])
					r25 = (r26 + r12)
					r12 = fma(r24, K[24], r15)
					r15 = (0.0 - K[42])
					r24 = (r23 + r15)
					r15 = (r25 * K[14])
					r23 = (r25 * K[8])
					r26 = (r25 * K[11])
					r25 = (0.0 - K[41])
					r27 = (r12 + r25)
					r12 = fma(r24, K[15], r15)
					r15 = fma(r24, K[9], r23)
					r23 = fma(r24, K[12], r26)
					r26 = fma(r27, K[16], r12)
					r12 = fma(r27, K[10], r15)
					r15 = fma(r27, K[13], r23)
					r27 = (0.0 + r26)
					r26 = (0.0 + r12)
					r12 = (0.0 + r15)
					r21 = r26
					r22 = r12
					r17 = r27
					r14 = r26
					r5 = r12
					r16 = r27
				end
				r27 = (r21 * r21)
				r12 = rsq(r9)
				r9 = fma(r22, r22, r27)
				r27 = fma(r17, r17, r9)
				r9 = (r7 * r12)
				r7 = sqrt(r27)
				r26 = (r8 * r12)
				r8 = (r6 * r12)
				r12 = (r7 > 0.0)
				if r12 then
					r12 = (r14 * 2)
					r14 = rsq(r27)
					r27 = (r5 * 2)
					r5 = (r14 * r21)
					r21 = (r14 * r22)
					r22 = (r14 * r17)
					r14 = (r9 * r5)
					r5 = (r16 * 2)
					r16 = fma(r26, r21, r14)
					r26 = fma(r8, r22, r16)
					r22 = fma(r26, r12, r10)
					r12 = fma(r26, r27, r11)
					r27 = fma(r26, r5, r13)
					r18 = r22
					r19 = r27
					r20 = r12
				end
			end
			r12 = (K[51] + r18)
			r18 = (K[50] + r19)
			r19 = (K[44] + r20)
			r20 = fma(K[39], r12, K[27])
			r12 = fma(K[39], r19, K[26])
			r19 = fma(K[39], r18, K[29])
			r18 = (r20 * W[11][1])
			r27 = (r20 * W[10][1])
			r22 = (r20 * W[9][1])
			r13 = (r20 * W[8][1])
			r20 = fma(r12, W[11][2], r18)
			r18 = fma(r12, W[10][2], r27)
			r27 = fma(r12, W[9][2], r22)
			r22 = fma(r12, W[8][2], r13)
			r12 = fma(r19, W[11][3], r20)
			r20 = fma(r19, W[10][3], r18)
			r18 = fma(r19, W[9][3], r27)
			r27 = fma(r19, W[8][3], r22)
			r22 = (r12 + W[11][4])
			r12 = (r20 + W[10][4])
			r20 = (r18 + W[9][4])
			r18 = (r27 + W[8][4])
			r2 = r18
			r4 = r20
			r1 = r12
			r3 = r22
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

